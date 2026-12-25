//! The other way round: a machine of ours registers here, and a viewer visits it.
//!
//! The server takes registrations by UDP and answers by TCP on the same port, as RustDesk's
//! servers do. The viewer checks who the machine is with RustDesk's `secure_connection`. What
//! it sends after that is written from RustDesk's client.
//!
//! `visit <how> <password> <frames>` on standard input starts a visit. `how` is `punch`, where
//! the machine picks the relay ID, or `relay`, where the viewer does, or `local`, where the
//! machine says where it is in the network that both are in, or `through`, where both go through
//! their routers. `files` goes by the first
//! way, and then on in `copier.rs`. An address and port instead goes there without a server, a
//! check or encryption, as RustDesk's client does for an address. `visit nearby <port>` looks
//! for machines instead; see `lan.rs`. The lines that begin with `visit` on standard output say how it goes.
use crate::{
    base_key,
    message::*,
    rendezvous::*,
    rustdesk::{self, secure_connection, AddrMangle},
    server_keys,
    shims::Sha256,
    signed_id_pk,
    stream::Stream,
    tcp,
    world::{pair, receive, report, send, tell, Waiting},
    ResultType,
};
use anyhow::{anyhow, bail};
use protobuf::Message as _;
use std::{
    net::SocketAddr,
    sync::{
        atomic::{AtomicU16, Ordering},
        Arc, Mutex, OnceLock,
    },
};
use tokio::{
    net::{TcpStream, UdpSocket},
    sync::{mpsc, Notify},
};

/// A viewer somewhere on the Internet, as the server would see it.
const VIEWER: [u8; 4] = [203, 0, 113, 9];

/// Every visit comes from a new port. The machine takes the same one for a repeated request.
static PORT: AtomicU16 = AtomicU16::new(50_000);

#[derive(Default)]
struct Machine {
    id: String,
    pk: Vec<u8>,
    address: Option<SocketAddr>,
}

static MACHINE: Mutex<Option<Machine>> = Mutex::new(None);
static VISITS: OnceLock<mpsc::UnboundedSender<String>> = OnceLock::new();

pub fn command(line: &str) {
    if let Some(visits) = VISITS.get() {
        let _ = visits.send(line.to_owned());
    }
}

pub async fn serve() {
    let relay = tcp::new_listener("127.0.0.1:0", false).await.unwrap();
    let relay_name = relay.local_addr().unwrap().to_string();
    tokio::spawn(async move {
        let waiting: Waiting = Default::default();
        while let Ok((stream, _)) = relay.accept().await {
            let waiting = waiting.clone();
            tokio::spawn(async move { report("relay", pair(stream, waiting).await) });
        }
    });
    let listener = tcp::new_listener("127.0.0.1:0", false).await.unwrap();
    let port = listener.local_addr().unwrap().port();
    let udp = Arc::new(UdpSocket::bind(("127.0.0.1", port)).await.unwrap());
    println!("registry {port}");
    let registered = Arc::new(Notify::new());
    let (udp_in, on_registered) = (udp.clone(), registered.clone());
    tokio::spawn(async move { report("registry", register(udp_in, on_registered).await) });
    // The machine answers a viewer through a connection of its own.
    let (answers_in, mut answers) = mpsc::unbounded_channel();
    let (udp_out, relay_out) = (udp.clone(), relay_name.clone());
    tokio::spawn(async move {
        while let Ok((stream, address)) = listener.accept().await {
            let (answers, udp, relay) = (answers_in.clone(), udp_out.clone(), relay_out.clone());
            tokio::spawn(async move {
                report("registry", client(Stream::from(stream, address), address, &udp, &relay, answers).await)
            });
        }
    });
    let (visits_in, mut visits) = mpsc::unbounded_channel::<String>();
    let _ = VISITS.set(visits_in);
    tokio::spawn(async move {
        while let Some(line) = visits.recv().await {
            if let Some(port) = line.strip_prefix("visit nearby ").and_then(|port| port.parse().ok()) {
                if let Err(e) = crate::lan::search(port).await {
                    tell(&format!("visit failed: {e}"));
                }
                continue;
            }
            if let [_, address, password, frames] = line.split(' ').collect::<Vec<_>>()[..] {
                if rustdesk::is_domain_port_str(address) || address.parse::<SocketAddr>().is_ok() {
                    if let Err(e) = visit_address(address, password, frames).await {
                        tell(&format!("visit failed: {e}"));
                    }
                    continue;
                }
            }
            while MACHINE.lock().unwrap().is_none() {
                registered.notified().await;
            }
            if let Err(e) = visit(&line, &udp, &relay_name, &mut answers).await {
                tell(&format!("visit failed: {e}"));
            }
        }
    });
}

/// Where a machine in the viewer's network says it is.
static LOCAL: Mutex<Option<mpsc::UnboundedSender<LocalAddr>>> = Mutex::new(None);

/// The viewers that wait here for an answer of the machine, by their address. The machine's own
/// address comes with it.
type Answer = (rendezvous_message::Union, SocketAddr);
static ASKING: Mutex<Vec<(SocketAddr, mpsc::UnboundedSender<Answer>)>> = Mutex::new(Vec::new());

fn asking(viewer: SocketAddr) -> Option<mpsc::UnboundedSender<Answer>> {
    let mut all = ASKING.lock().unwrap();
    all.iter().position(|(who, _)| *who == viewer).map(|i| all.remove(i).1)
}

/// Someone who connects by TCP: the machine with an answer, or a viewer that asks for it.
async fn client(
    mut s: Stream,
    address: SocketAddr,
    udp: &UdpSocket,
    relay: &str,
    answers: mpsc::UnboundedSender<RelayResponse>,
) -> ResultType<()> {
    while let Some(bytes) = s.next().await {
        match RendezvousMessage::parse_from_bytes(&bytes?)?.union {
            Some(rendezvous_message::Union::RelayResponse(rr)) => {
                match asking(AddrMangle::decode(&rr.socket_addr)) {
                    Some(asking) => drop(asking.send((rendezvous_message::Union::RelayResponse(rr), address))),
                    None => drop(answers.send(rr)),
                }
            }
            Some(rendezvous_message::Union::PunchHoleSent(sent)) => {
                let asking = asking(AddrMangle::decode(&sent.socket_addr)).ok_or_else(|| anyhow!("nobody asked to punch"))?;
                let _ = asking.send((rendezvous_message::Union::PunchHoleSent(sent), address));
            }
            Some(rendezvous_message::Union::LocalAddr(local)) => {
                let waiting = LOCAL.lock().unwrap().take().ok_or_else(|| anyhow!("nobody asked for a local address"))?;
                let _ = waiting.send(local);
            }
            Some(rendezvous_message::Union::PunchHoleRequest(ph)) => {
                let (id, pk, machine) = {
                    let machine = MACHINE.lock().unwrap();
                    let machine = machine.as_ref().ok_or_else(|| anyhow!("no machine"))?;
                    (machine.id.clone(), machine.pk.clone(), machine.address.unwrap())
                };
                if ph.id != id || ph.licence_key != base_key() {
                    bail!("a viewer asks for {}", ph.id);
                }
                let (answer_in, mut answer) = mpsc::unbounded_channel();
                ASKING.lock().unwrap().push((address, answer_in));
                let mut request = RendezvousMessage::new();
                request.set_punch_hole(PunchHole {
                    socket_addr: AddrMangle::encode(address).into(),
                    relay_server: relay.into(),
                    nat_type: ph.nat_type,
                    ..Default::default()
                });
                udp.send_to(&request.write_to_bytes()?, machine).await?;
                let known = signed_id_pk(&id, &pk, 0, &server_keys().1);
                let mut reply = RendezvousMessage::new();
                match answer.recv().await.ok_or_else(|| anyhow!("no answer"))? {
                    (rendezvous_message::Union::RelayResponse(mut rr), _) => {
                        rr.socket_addr = Default::default();
                        rr.set_pk(known.into());
                        reply.set_relay_response(rr);
                    }
                    (rendezvous_message::Union::PunchHoleSent(sent), from) => {
                        let mut response = PunchHoleResponse {
                            socket_addr: AddrMangle::encode(from).into(),
                            pk: known.into(),
                            relay_server: sent.relay_server,
                            ..Default::default()
                        };
                        response.set_nat_type(sent.nat_type.enum_value_or_default());
                        reply.set_punch_hole_response(response);
                    }
                    other => bail!("unexpected {other:?}"),
                }
                s.send(&reply).await?;
            }
            other => bail!("unexpected {other:?}"),
        }
    }
    Ok(())
}

/// Takes the key of a machine first and then its ID, and forgets the key once, so that the
/// machine has to send it again.
async fn register(udp: Arc<UdpSocket>, registered: Arc<Notify>) -> ResultType<()> {
    let mut buffer = [0; 2048];
    let mut known = Machine::default();
    let mut forgot = false;
    loop {
        let (length, from) = udp.recv_from(&mut buffer).await?;
        let mut reply = RendezvousMessage::new();
        match RendezvousMessage::parse_from_bytes(&buffer[..length])?.union {
            Some(rendezvous_message::Union::RegisterPk(rk)) => {
                if rk.pk.len() != 32 || rk.uuid.is_empty() {
                    bail!("bad key message");
                }
                known = Machine { id: rk.id, pk: rk.pk.to_vec(), address: None };
                let result = register_pk_response::Result::OK.into();
                reply.set_register_pk_response(RegisterPkResponse { result, ..Default::default() });
            }
            Some(rendezvous_message::Union::RegisterPeer(rp)) => {
                let request_pk = rp.id != known.id || !forgot;
                forgot = true;
                if !request_pk {
                    let machine = Machine { id: rp.id, pk: known.pk.clone(), address: Some(from) };
                    *MACHINE.lock().unwrap() = Some(machine);
                    registered.notify_waiters();
                }
                reply.set_register_peer_response(RegisterPeerResponse { request_pk, ..Default::default() });
            }
            other => bail!("unexpected {other:?}"),
        }
        udp.send_to(&reply.write_to_bytes()?, from).await?;
    }
}

async fn visit(
    line: &str,
    udp: &UdpSocket,
    relay: &str,
    answers: &mut mpsc::UnboundedReceiver<RelayResponse>,
) -> ResultType<()> {
    let [_, how, password, frames] = line.split(' ').collect::<Vec<_>>()[..] else { bail!("bad command") };
    let (id, pk, address) = {
        let machine = MACHINE.lock().unwrap();
        let machine = machine.as_ref().ok_or_else(|| anyhow!("no machine"))?;
        (machine.id.clone(), machine.pk.clone(), machine.address.unwrap())
    };
    let viewer = SocketAddr::from((VIEWER, PORT.fetch_add(1, Ordering::Relaxed)));
    let socket_addr = AddrMangle::encode(viewer).into();
    let mut request = RendezvousMessage::new();
    if how == "local" {
        let (local_in, mut local) = mpsc::unbounded_channel();
        *LOCAL.lock().unwrap() = Some(local_in);
        request.set_fetch_local_addr(FetchLocalAddr { socket_addr, relay_server: relay.into(), ..Default::default() });
        udp.send_to(&request.write_to_bytes()?, address).await?;
        let answer = local.recv().await.ok_or_else(|| anyhow!("no answer"))?;
        if AddrMangle::decode(&answer.socket_addr) != viewer || answer.id != id || answer.relay_server != relay {
            bail!("wrong answer: {answer:?}");
        }
        let to = AddrMangle::decode(&answer.local_addr);
        let mut s = Stream::from(TcpStream::connect(to).await?, to);
        let known = signed_id_pk(&id, &pk, 0, &server_keys().1);
        secure_connection(&id, known, &base_key(), &mut s).await?;
        if !s.is_secured() {
            bail!("not encrypted");
        }
        return session(&mut s, &id, password, frames.parse()?).await;
    }
    if how == "through" {
        // A connection to the server gives the viewer the port that the machine hears of.
        let port = udp.local_addr()?.port();
        let to_server = tcp::FramedStream::new(format!("127.0.0.1:{port}"), None, 1000).await?;
        let ours = to_server.local_addr();
        let (answer_in, mut answer) = mpsc::unbounded_channel();
        ASKING.lock().unwrap().push((ours, answer_in));
        request.set_punch_hole(PunchHole {
            socket_addr: AddrMangle::encode(ours).into(),
            relay_server: relay.into(),
            nat_type: NatType::ASYMMETRIC.into(),
            ..Default::default()
        });
        udp.send_to(&request.write_to_bytes()?, address).await?;
        let Some((rendezvous_message::Union::PunchHoleSent(sent), to)) = answer.recv().await else {
            bail!("the machine did not punch")
        };
        if sent.id != id || sent.relay_server != relay {
            bail!("wrong answer: {sent:?}");
        }
        drop(to_server);
        // As RustDesk's `connect_tcp_local`: once, from the same port.
        let mut s = Stream::Tcp(tcp::FramedStream::new(to, Some(ours), 1000).await?);
        let known = signed_id_pk(&id, &pk, 0, &server_keys().1);
        secure_connection(&id, known, &base_key(), &mut s).await?;
        if !s.is_secured() {
            bail!("not encrypted");
        }
        return session(&mut s, &id, password, frames.parse()?).await;
    }
    let ours = "visitor-0123";
    if how != "relay" {
        let nat_type = NatType::ASYMMETRIC.into();
        request.set_punch_hole(PunchHole { socket_addr, relay_server: relay.into(), nat_type, ..Default::default() });
    } else {
        let (uuid, relay_server) = (ours.into(), relay.into());
        // The machine goes only where a server sent it before.
        request.set_request_relay(RequestRelay { socket_addr, uuid, relay_server, secure: true, ..Default::default() });
    }
    udp.send_to(&request.write_to_bytes()?, address).await?;
    let answer = answers.recv().await.ok_or_else(|| anyhow!("no answer"))?;
    if !answer.refuse_reason.is_empty() {
        bail!("refused: {}", answer.refuse_reason);
    }
    if AddrMangle::decode(&answer.socket_addr) != viewer {
        bail!("the answer is for another viewer");
    }
    let uuid = if how != "relay" {
        if answer.relay_server != relay || answer.id() != id {
            bail!("wrong answer: {answer:?}");
        }
        answer.uuid
    } else {
        ours.to_owned()
    };

    let mut s = Stream::from(TcpStream::connect(relay).await?, relay.parse()?);
    let mut request = RendezvousMessage::new();
    request.set_request_relay(RequestRelay { licence_key: base_key(), id: id.clone(), uuid, ..Default::default() });
    s.send(&request).await?;
    let known = signed_id_pk(&id, &pk, 0, &server_keys().1);
    secure_connection(&id, known, &base_key(), &mut s).await?;
    if !s.is_secured() {
        bail!("not encrypted");
    }
    if how == "files" {
        return crate::copier::session(&mut s, &id, password, frames).await;
    }
    session(&mut s, &id, password, frames.parse()?).await
}

async fn visit_address(address: &str, password: &str, frames: &str) -> ResultType<()> {
    let to: SocketAddr = address.parse()?;
    let mut s = Stream::from(TcpStream::connect(to).await?, to);
    session(&mut s, address, password, frames.parse()?).await
}

pub fn sha256(parts: &[&[u8]]) -> Vec<u8> {
    let mut hasher = Sha256::new();
    parts.iter().for_each(|part| hasher.update(part));
    hasher.finalize().to_vec()
}

/// Logs in, watches some frames, moves the mouse, presses a key and leaves.
async fn session(s: &mut Stream, id: &str, password: &str, frames: usize) -> ResultType<()> {
    let (mut seen, mut bytes, mut probes) = (0, 0, 0);
    let mut last_pts = -1;
    loop {
        match receive(s).await?.union {
            Some(message::Union::Hash(hash)) => {
                let hashed = sha256(&[password.as_bytes(), hash.salt.as_bytes()]);
                let supported_decoding = Some(SupportedDecoding { ability_vp9: 1, ability_av1: 1, ..Default::default() });
                let option = OptionMessage { supported_decoding: supported_decoding.into(), ..Default::default() };
                let request = LoginRequest {
                    username: id.into(),
                    password: sha256(&[&hashed, hash.challenge.as_bytes()]).into(),
                    my_id: "987654321".into(),
                    my_name: "visitor".into(),
                    my_platform: "Linux".into(),
                    session_id: 7,
                    version: "1.5.5".into(),
                    option: Some(option).into(),
                    ..Default::default()
                };
                send(s, |m| m.set_login_request(request)).await?;
            }
            Some(message::Union::LoginResponse(response)) => match response.union {
                Some(login_response::Union::PeerInfo(info)) => {
                    let sizes: Vec<_> = info.displays.iter().map(|d| format!("{}x{}", d.width, d.height)).collect();
                    tell(&format!("visit login {} {} {}", info.platform.replace(' ', "_"), info.version, sizes.join(",")));
                }
                Some(login_response::Union::Error(error)) => {
                    tell(&format!("visit refused {error}"));
                    return Ok(());
                }
                _ => bail!("empty login response"),
            },
            Some(message::Union::TestDelay(probe)) if !probe.from_client => {
                probes += 1;
                send(s, |m| m.set_test_delay(probe)).await?;
            }
            Some(message::Union::VideoFrame(frame)) => {
                let Some(video_frame::Union::Vp9s(vp9s)) = frame.union else { bail!("not VP9") };
                for frame in vp9s.frames {
                    if seen == 0 && !frame.key {
                        bail!("the first frame is no key frame");
                    }
                    if frame.pts <= last_pts {
                        bail!("time goes back at {seen}");
                    }
                    last_pts = frame.pts;
                    bytes += frame.data.len();
                    seen += 1;
                }
                if seen == 1 {
                    send(s, |m| m.set_mouse_event(MouseEvent { x: 11, y: 22, ..Default::default() })).await?;
                    let mut key = KeyEvent { press: true, ..Default::default() };
                    key.set_unicode('ö' as u32);
                    send(s, |m| m.set_key_event(key)).await?;
                }
                if seen >= frames && probes > 0 {
                    let mut misc = Misc::new();
                    misc.set_close_reason("Closed manually by the peer".into());
                    send(s, |m| m.set_misc(misc)).await?;
                    tell(&format!("visit done {seen} {bytes}"));
                    return Ok(());
                }
            }
            _ => {}
        }
    }
}
