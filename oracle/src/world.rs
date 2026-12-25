//! A rendezvous server, a relay and one controlled machine, on loopback ports. The machine
//! also takes connections by address, as RustDesk does when allowed to.
//!
//! The machine uses RustDesk's own identity handshake and password check. The servers and
//! the order of messages after login are written from how RustDesk's client and host use them.
//!
//! A test can take the machine away, with a line on standard input: `cut` closes its
//! connections without a goodbye, `offline` also lets the server say that it is offline, and
//! `online` ends that.
use crate::{
    base_key, files::{Data, Files}, host_keys,
    message::{option_message::BoolOption, *}, rendezvous::*, rustdesk, server,
    server_keys, signed_id_pk, stream::Stream, tcp, ResultType, PEER_ID,
};
use anyhow::{anyhow, bail};
use bytes::Bytes;
use protobuf::Message as _;
use std::{
    collections::HashMap,
    io::Write,
    sync::{
        atomic::{AtomicBool, Ordering},
        Mutex,
    },
    time::{Duration, Instant},
};
use tokio::{io::AsyncReadExt, net::TcpStream, sync::Notify};

/// Test values, also used by the MoonBit side.
const PASSWORD: &str = "oracle-password";
const PASSWORD_WITH_2FA: &str = "oracle-password-2fa";
const CODE_2FA: &str = "123456";
const OFFLINE_ID: &str = "222222222";
/// Too large for a JavaScript number, as RustDesk's hashed IDs are.
const CURSOR_ID: u64 = 0xfedc_ba98_7654_3211;

static CUT: Notify = Notify::const_new();
static OFFLINE: AtomicBool = AtomicBool::new(false);

/// The sessions that passed the second factor, by the viewer's ID and number, and when they
/// were last heard. RustDesk asks them for no other code for 30 seconds, unless they left.
static PASSED: Mutex<Vec<((String, u64), Instant)>> = Mutex::new(Vec::new());

/// Carries out a line from standard input.
pub fn command(line: &str) {
    match line {
        "cut" | "offline" => {
            OFFLINE.store(line == "offline", Ordering::SeqCst);
            CUT.notify_waiters();
        }
        "online" => OFFLINE.store(false, Ordering::SeqCst),
        line if line.starts_with("visit ") => crate::visitor::command(line),
        other => eprintln!("unknown command: {other}"),
    }
}

fn passed(lr: &LoginRequest) -> bool {
    let mut all = PASSED.lock().unwrap();
    all.retain(|(_, heard)| heard.elapsed() < Duration::from_secs(30));
    all.iter().any(|(key, _)| *key == (lr.my_id.clone(), lr.session_id))
}

/// Remembers the session as heard just now, or forgets it.
fn remember(lr: &LoginRequest, on: bool) {
    let key = (lr.my_id.clone(), lr.session_id);
    let mut all = PASSED.lock().unwrap();
    all.retain(|(other, _)| *other != key);
    if on {
        all.push((key, Instant::now()));
    }
}

pub async fn serve() {
    let relay = tcp::new_listener("127.0.0.1:0", false).await.unwrap();
    let relay_addr = relay.local_addr().unwrap().to_string();
    println!("relay {}", relay.local_addr().unwrap().port());
    tokio::task::spawn(async move {
        let waiting = std::sync::Arc::new(std::sync::Mutex::new(HashMap::new()));
        while let Ok((stream, _)) = relay.accept().await {
            let waiting = waiting.clone();
            tokio::spawn(async move { report("relay", pair(stream, waiting).await) });
        }
    });
    let direct = tcp::new_listener("127.0.0.1:0", false).await.unwrap();
    println!("direct {}", direct.local_addr().unwrap().port());
    tokio::spawn(async move {
        while let Ok((stream, addr)) = direct.accept().await {
            tokio::spawn(async move { report("direct", controlled(Stream::from(stream, addr), false).await) });
        }
    });
    // `rendezvous_kx` offers encryption as soon as a client connects, as newer servers do.
    // It also wants everybody at the relay. `rendezvous_lan` takes the viewer and the machine for
    // neighbours, and with `rendezvous_punch` they are behind routers that can be punched.
    for (name, offers, way) in [
        ("rendezvous", false, Way::Unreachable),
        ("rendezvous_kx", true, Way::Relay),
        ("rendezvous_lan", false, Way::Lan),
        ("rendezvous_punch", false, Way::Punch),
    ] {
        let listener = tcp::new_listener("127.0.0.1:0", false).await.unwrap();
        println!("{name} {}", listener.local_addr().unwrap().port());
        let relay_addr = relay_addr.clone();
        tokio::spawn(async move {
            while let Ok((stream, addr)) = listener.accept().await {
                let relay_addr = relay_addr.clone();
                tokio::spawn(async move {
                    let result = rendezvous(Stream::from(stream, addr), addr, offers, way, relay_addr).await;
                    report("rendezvous", result)
                });
            }
        });
    }
}

pub fn report(name: &str, result: ResultType<()>) {
    if let Err(e) = result {
        eprintln!("{name}: {e}");
    }
}

/// One line on standard output for the test to read.
pub fn tell(line: &str) {
    let mut out = std::io::stdout().lock();
    let _ = writeln!(out, "{line}").and_then(|_| out.flush());
}

/// How a viewer can reach the machine.
#[derive(Clone, Copy, PartialEq)]
enum Way {
    /// At an address where nobody answers, so that the viewer has to ask for a relay.
    Unreachable,
    Relay,
    Lan,
    Punch,
}

/// Lets the viewer in through the machine's router, as RustDesk's `punch_tcp_until_connected`
/// does, and gives the address that the server would have seen.
async fn punch(viewer: std::net::SocketAddr) -> ResultType<std::net::SocketAddr> {
    let listener = tcp::new_listener("127.0.0.1:0", true).await?;
    let address = listener.local_addr()?;
    let _ = tcp::FramedStream::new(viewer, Some(address), 30).await;
    tokio::spawn(async move {
        let until = tokio::time::Instant::now() + Duration::from_secs(18);
        let punch = rustdesk::punch_until(until, viewer, |ms| async move {
            Ok(Stream::Tcp(tcp::FramedStream::new(viewer, Some(address), ms).await?))
        });
        let stream = tokio::select! {
            Some(stream) = punch => stream,
            Ok((stream, addr)) = listener.accept() => Stream::from(stream, addr),
            else => return,
        };
        report("machine", controlled(stream, true).await);
    });
    Ok(address)
}

async fn rendezvous(mut s: Stream, viewer: std::net::SocketAddr, offers: bool, way: Way, relay: String) -> ResultType<()> {
    let mut first = None;
    if offers {
        first = server::offer(&mut s).await?;
    }
    loop {
        let bytes = match first.take() {
            Some(bytes) => bytes,
            None => match s.next().await {
                Some(bytes) => bytes?.freeze(),
                None => return Ok(()),
            },
        };
        let mut reply = RendezvousMessage::new();
        match RendezvousMessage::parse_from_bytes(&bytes)?.union {
            Some(rendezvous_message::Union::PunchHoleRequest(ph)) => {
                let failure = if ph.licence_key != base_key() {
                    Some(punch_hole_response::Failure::LICENSE_MISMATCH)
                } else if ph.id == OFFLINE_ID || OFFLINE.load(Ordering::SeqCst) {
                    Some(punch_hole_response::Failure::OFFLINE)
                } else if ph.id != PEER_ID {
                    Some(punch_hole_response::Failure::ID_NOT_EXIST)
                } else {
                    None
                };
                if let Some(failure) = failure {
                    reply.set_punch_hole_response(PunchHoleResponse { failure: failure.into(), ..Default::default() });
                } else if way == Way::Lan && !ph.force_relay {
                    // The machine listens for the viewer, as RustDesk's `accept_connection_` does.
                    let home = tcp::new_listener("127.0.0.1:0", true).await?;
                    let mut response = PunchHoleResponse {
                        socket_addr: rustdesk::AddrMangle::encode(home.local_addr()?).into(),
                        pk: known(),
                        relay_server: relay.clone(),
                        ..Default::default()
                    };
                    response.set_is_local(true);
                    reply.set_punch_hole_response(response);
                    tokio::spawn(async move {
                        if let Ok((stream, addr)) = home.accept().await {
                            report("machine", controlled(Stream::from(stream, addr), true).await);
                        }
                    });
                } else if way == Way::Relay || ph.force_relay || ph.nat_type == NatType::SYMMETRIC.into() {
                    // The machine picks the uuid and goes to the relay on its own.
                    let uuid = format!("machine-{}", hex(&sodiumoxide::randombytes::randombytes(8)));
                    let mut rr = RelayResponse { uuid: uuid.clone(), relay_server: relay.clone(), ..Default::default() };
                    rr.set_pk(known());
                    reply.set_relay_response(rr);
                    start_machine(relay.clone(), uuid);
                } else if way == Way::Punch {
                    let mut response = PunchHoleResponse {
                        socket_addr: rustdesk::AddrMangle::encode(punch(viewer).await?).into(),
                        pk: known(),
                        relay_server: relay.clone(),
                        ..Default::default()
                    };
                    response.set_nat_type(NatType::ASYMMETRIC);
                    reply.set_punch_hole_response(response);
                } else {
                    // An address nobody answers on, so that the viewer has to ask for a relay.
                    reply.set_punch_hole_response(PunchHoleResponse {
                        socket_addr: vec![1; 8].into(),
                        pk: known(),
                        relay_server: relay.clone(),
                        ..Default::default()
                    });
                }
            }
            Some(rendezvous_message::Union::RequestRelay(rr)) => {
                if rr.id != PEER_ID {
                    bail!("relay asked for {}", rr.id);
                }
                start_machine(relay.clone(), rr.uuid);
                reply.set_relay_response(RelayResponse::new());
            }
            other => bail!("unexpected {other:?}"),
        }
        s.send(&reply).await?;
    }
}

/// The machine's identity, signed by the server.
fn known() -> Bytes {
    signed_id_pk(PEER_ID, &host_keys().0 .0, 0, &server_keys().1).into()
}

fn start_machine(relay: String, uuid: String) {
    tokio::spawn(async move { report("machine", machine(relay, uuid).await) });
}

pub type Waiting = std::sync::Arc<std::sync::Mutex<HashMap<String, TcpStream>>>;

/// Joins the two connections that name the same uuid and passes bytes between them.
pub async fn pair(mut stream: TcpStream, waiting: Waiting) -> ResultType<()> {
    // Reads exactly one frame; what follows belongs to the other side.
    let first = stream.read_u8().await?;
    let mut length = first as usize;
    for i in 1..=(first & 3) as usize {
        length |= (stream.read_u8().await? as usize) << (8 * i);
    }
    let mut frame = vec![0; length >> 2];
    stream.read_exact(&mut frame).await?;
    let Some(rendezvous_message::Union::RequestRelay(rr)) = RendezvousMessage::parse_from_bytes(&frame)?.union else {
        bail!("expected a relay request")
    };
    if rr.licence_key != base_key() {
        bail!("wrong key");
    }
    let other = waiting.lock().unwrap().remove(&rr.uuid);
    match other {
        Some(mut other) => {
            let _ = tokio::io::copy_bidirectional(&mut stream, &mut other).await;
        }
        None => {
            waiting.lock().unwrap().insert(rr.uuid, stream);
        }
    }
    Ok(())
}

pub async fn send(s: &mut Stream, fill: impl FnOnce(&mut Message)) -> ResultType<()> {
    let mut msg = Message::new();
    fill(&mut msg);
    s.send(&msg).await
}

pub async fn receive(s: &mut Stream) -> ResultType<Message> {
    let bytes = s.next().await.ok_or_else(|| anyhow!("viewer left"))??;
    Ok(Message::parse_from_bytes(&bytes)?)
}

async fn login_error(s: &mut Stream, error: &str) -> ResultType<()> {
    let mut response = LoginResponse::new();
    response.set_error(error.to_owned());
    send(s, |m| m.set_login_response(response)).await
}

/// Waits for a login that RustDesk's check accepts.
async fn login(s: &mut Stream, secure: bool) -> ResultType<LoginRequest> {
    let hash = Hash { salt: "s4lt".into(), challenge: hex(&sodiumoxide::randombytes::randombytes(3)), ..Default::default() };
    send(s, |m| m.set_hash(hash.clone())).await?;
    // RustDesk says what it denies right after, before anybody logs in.
    let denied = PermissionInfo { permission: permission_info::Permission::Restart.into(), enabled: false, ..Default::default() };
    let mut misc = Misc::new();
    misc.set_permission_info(denied);
    send(s, |m| m.set_misc(misc)).await?;
    let mut connection = rustdesk::Connection { hash, lr: LoginRequest::new() };
    let mut needs_code = false;
    loop {
        match receive(s).await?.union {
            Some(message::Union::LoginRequest(lr)) => {
                connection.lr = lr;
                let name = &connection.lr.username;
                // RustDesk takes an address from anybody; we want it only where it belongs.
                let expected = match secure {
                    true => name == PEER_ID,
                    false => rustdesk::is_ip_str(name) || rustdesk::is_domain_port_str(name),
                };
                if !expected {
                    login_error(s, "Offline").await?;
                } else if connection.lr.password.is_empty() {
                    login_error(s, "Empty Password").await?;
                } else if connection.validate_password_plain(PASSWORD) {
                    return Ok(connection.lr);
                } else if connection.validate_password_plain(PASSWORD_WITH_2FA) {
                    if passed(&connection.lr) {
                        return Ok(connection.lr);
                    }
                    needs_code = true;
                    login_error(s, "2FA Required").await?;
                } else {
                    login_error(s, "Wrong Password").await?;
                }
            }
            Some(message::Union::Auth2fa(auth)) if needs_code => {
                if auth.code == CODE_2FA {
                    remember(&connection.lr, true);
                    return Ok(connection.lr);
                }
                login_error(s, "Wrong 2FA Code").await?;
            }
            // A viewer may answer a delay test at any time.
            Some(message::Union::TestDelay(_)) => {}
            other => bail!("unexpected before login: {other:?}"),
        }
    }
}

async fn machine(relay: String, uuid: String) -> ResultType<()> {
    let stream = TcpStream::connect(&relay).await?;
    let addr = stream.peer_addr()?;
    let mut s = Stream::from(stream, addr);
    let mut request = RendezvousMessage::new();
    request.set_request_relay(RequestRelay { licence_key: base_key(), uuid, ..Default::default() });
    s.send(&request).await?;
    controlled(s, true).await
}

/// Runs a session until it ends or a test cuts it.
async fn controlled(s: Stream, secure: bool) -> ResultType<()> {
    tokio::select! {
        result = session(s, secure) => result,
        _ = CUT.notified() => Ok(()),
    }
}

async fn session(mut s: Stream, secure: bool) -> ResultType<()> {
    rustdesk::identity_handshake(&mut s, secure).await?;
    if s.is_secured() != secure {
        bail!("viewer declined encryption");
    }
    let lr = login(&mut s, secure).await?;
    tell(&format!("login {}", hex(&lr.write_to_bytes()?)));
    let files = match &lr.union {
        Some(login_request::Union::FileTransfer(wanted)) => Some(wanted.clone()),
        _ => None,
    };

    let display = |x, width, height| DisplayInfo { x, width, height, online: true, scale: 1.0, ..Default::default() };
    let mut response = LoginResponse::new();
    response.set_peer_info(PeerInfo {
        username: "oracle".into(),
        hostname: "machine".into(),
        platform: "Linux".into(),
        version: "1.5.5".into(),
        // RustDesk names none in a session for files.
        displays: match files {
            Some(_) => vec![],
            None => vec![display(0, 1920, 1080), display(1920, 1280, 720)],
        },
        ..Default::default()
    });
    send(&mut s, |m| m.set_login_response(response)).await?;
    if let Some(wanted) = files {
        return serve_files(s, lr, wanted).await;
    }
    send(&mut s, |m| m.set_test_delay(TestDelay { time: 12345, last_delay: 7, target_bitrate: 900, ..Default::default() })).await?;
    let colors = include_bytes!("../testdata/cursor.zst").to_vec().into();
    let cursor = CursorData { id: CURSOR_ID, hotx: 1, hoty: 2, width: 24, height: 24, colors, ..Default::default() };
    send(&mut s, |m| m.set_cursor_data(cursor)).await?;

    let clips = [clip(include_bytes!("../testdata/screen0.vp9")), clip(include_bytes!("../testdata/screen1.vp9"))];
    let (mut shown, mut next) = (0, 0);
    let sound = packets(include_bytes!("../testdata/sound.opus"));
    let mut heard = 0;
    let mut hears = lr.option.disable_audio != BoolOption::Yes.into();
    if hears {
        send_sound_format(&mut s).await?;
    }
    let started = tokio::time::Instant::now();
    let mut tick = tokio::time::interval(std::time::Duration::from_millis(33));
    tick.set_missed_tick_behavior(tokio::time::MissedTickBehavior::Skip);
    let mut sound_tick = tokio::time::interval(std::time::Duration::from_millis(10));
    loop {
        let msg = tokio::select! {
            // A dropped `next` loses nothing: RustDesk's own loops select on it too.
            msg = receive(&mut s) => msg?,
            _ = tick.tick() => {
                let (key, data) = &clips[shown][next];
                next = (next + 1) % clips[shown].len();
                let mut frame = VideoFrame { display: shown as i32, ..Default::default() };
                let pts = started.elapsed().as_millis() as i64;
                let frames = vec![EncodedVideoFrame { data: data.clone(), key: *key, pts, ..Default::default() }];
                frame.set_vp9s(EncodedVideoFrames { frames, ..Default::default() });
                send(&mut s, |m| m.set_video_frame(frame)).await?;
                continue;
            }
            _ = sound_tick.tick(), if hears => {
                let data = sound[heard].clone();
                heard = (heard + 1) % sound.len();
                send(&mut s, |m| m.set_audio_frame(AudioFrame { data, ..Default::default() })).await?;
                continue;
            }
        };
        // Everything the viewer sends, for the test to compare.
        tell(&format!("received {}", hex(&msg.write_to_bytes()?)));
        if passed(&lr) {
            remember(&lr, true);
        }
        // Copies something of its own for each clipboard it gets.
        if let Some(message::Union::Clipboard(_) | message::Union::MultiClipboards(_)) = msg.union {
            send(&mut s, |m| m.set_multi_clipboards(copy())).await?;
            continue;
        }
        let Some(message::Union::Misc(misc)) = msg.union else { continue };
        match misc.union {
            Some(misc::Union::CloseReason(_)) => {
                remember(&lr, false);
                return Ok(());
            }
            Some(misc::Union::SwitchDisplay(to)) if (to.display as usize) < clips.len() => {
                (shown, next) = (to.display as usize, 0);
            }
            // As in RustDesk, whoever turns the sound on hears about the format first.
            Some(misc::Union::Option(option)) if option.disable_audio != BoolOption::NotSet.into() => {
                let on = option.disable_audio != BoolOption::Yes.into();
                if on && !hears {
                    send_sound_format(&mut s).await?;
                    sound_tick.reset();
                }
                hears = on;
            }
            Some(misc::Union::RefreshVideo(_) | misc::Union::RefreshVideoDisplay(_)) => next = 0,
            _ => {}
        }
    }
}

/// A session for files, in the order of RustDesk's main loop.
async fn serve_files(mut s: Stream, lr: LoginRequest, wanted: FileTransfer) -> ResultType<()> {
    let (tx, mut rx) = tokio::sync::mpsc::unbounded_channel();
    let mut files = Files::new(&lr, tx);
    files.open(&wanted).await?;
    loop {
        tokio::select! {
            Some(data) = rx.recv() => {
                if let Data::RawMessage(bytes) = data {
                    s.send_raw(bytes).await?;
                }
            }
            msg = receive(&mut s) => match msg?.union {
                Some(message::Union::Misc(misc)) if misc.has_close_reason() => {
                    tell("files closed");
                    return Ok(());
                }
                Some(union) => files.receive(&mut s, union).await?,
                None => {}
            },
            // RustDesk looks every millisecond.
            _ = tokio::time::sleep(std::time::Duration::from_micros(100)), if files.is_reading() => {
                files.read(&mut s).await?
            }
        }
    }
}

async fn send_sound_format(s: &mut Stream) -> ResultType<()> {
    let mut misc = Misc::new();
    misc.set_audio_format(AudioFormat { sample_rate: 48000, channels: 2, ..Default::default() });
    send(s, |m| m.set_misc(misc)).await
}

/// Splits what make_sound.js wrote into Opus packets.
fn packets(mut file: &'static [u8]) -> Vec<Bytes> {
    let mut packets = Vec::new();
    while let Some((head, rest)) = file.split_first_chunk::<2>() {
        let length = u16::from_le_bytes(*head) as usize;
        packets.push(Bytes::from_static(&rest[..length]));
        file = &rest[length..];
    }
    packets
}

/// A copy in several formats, packed and not, with one that only Windows has.
fn copy() -> MultiClipboards {
    let clip = |format: ClipboardFormat, compress, content: &'static [u8]| Clipboard {
        format: format.into(),
        compress,
        content: Bytes::from_static(content),
        ..Default::default()
    };
    let mut special = clip(ClipboardFormat::Special, false, b"<Workbook/>");
    special.special_name = "XML Spreadsheet".into();
    let text = clip(ClipboardFormat::Text, true, include_bytes!("../testdata/copy.zst"));
    let html = clip(ClipboardFormat::Html, false, b"<b>copied</b>");
    MultiClipboards { clipboards: vec![text, html, special], ..Default::default() }
}

/// Splits what make_clips.c wrote into key flags and frames. Only the first is a key frame.
fn clip(mut file: &'static [u8]) -> Vec<(bool, Bytes)> {
    let mut frames = Vec::new();
    while let Some((head, rest)) = file.split_first_chunk::<5>() {
        let length = u32::from_le_bytes([head[0], head[1], head[2], head[3]]) as usize;
        frames.push((head[4] == 1, Bytes::from_static(&rest[..length])));
        file = &rest[length..];
    }
    frames
}

fn hex(bytes: &[u8]) -> String {
    bytes.iter().map(|b| format!("{b:02x}")).collect()
}
