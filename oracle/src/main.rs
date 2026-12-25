//! Checks the MoonBit handshakes against RustDesk's own code.
//!
//! `oracle vectors` prints recorded handshakes, for tests on every backend.
//! `oracle serve` opens one loopback port per case and prints `case port` lines. On each
//! port it runs the handshake, then echoes messages for as long as the stream is encrypted.
//! It also opens the ports of `world`: a rendezvous server and relay with a machine behind them.
extern crate self as hbb_common;
extern crate self as tokio_socks;

#[path = "../../.repos/rustdesk/libs/hbb_common/src/bytes_codec.rs"]
#[allow(dead_code)]
pub mod bytes_codec;
#[path = "../../.repos/rustdesk/libs/hbb_common/src/stream.rs"]
#[allow(dead_code, unexpected_cfgs)]
pub mod stream;
#[path = "../../.repos/rustdesk/libs/hbb_common/src/tcp.rs"]
#[allow(dead_code)]
pub mod tcp;

mod copier;
mod files;
mod lan;
/// RustDesk's own `fs.rs`: reads and writes files and folders, and keeps what is unfinished.
#[allow(dead_code, unexpected_cfgs)]
pub mod fs {
    include!(concat!(env!("OUT_DIR"), "/fs.rs"));
}
#[allow(dead_code)]
pub mod common {
    include!(concat!(env!("OUT_DIR"), "/common.rs"));
}
mod rustdesk;
mod shims;
mod vectors;
mod visitor;
mod world;
include!(concat!(env!("OUT_DIR"), "/protos/mod.rs"));

pub extern crate anyhow;
pub extern crate tokio;
pub use anyhow::bail;
pub use message as message_proto;
pub use shims::{compress, config, filetime, get_version_number, log, proxy, serde_json, websocket, whoami_hostname, wol, platform};
pub use stream::Stream;
/// Named by `tcp.rs` for its proxy support.
pub trait IntoTargetAddr<'a> {}

use message::{message as message_union, Message, PublicKey, SignedId};
use protobuf::Message as _;
use rendezvous::{rendezvous_message, IdPk, KeyExchange, KxParams, RendezvousMessage};
use rustdesk::*;
use sodiumoxide::crypto::{box_, secretbox, sign};
use tcp::{Encrypt, KxTranscript};

pub type ResultType<F, E = anyhow::Error> = anyhow::Result<F, E>;

pub fn timeout<T: std::future::Future>(ms: u64, future: T) -> tokio::time::Timeout<T> {
    tokio::time::timeout(std::time::Duration::from_millis(ms), future)
}

pub fn decode64(input: &str) -> Result<Vec<u8>, base64::DecodeError> {
    #[allow(deprecated)]
    base64::decode(input)
}

pub const PEER_ID: &str = "123456789";

/// The rendezvous server's signing keys. The MoonBit tests use the same seeds.
pub fn server_keys() -> (sign::PublicKey, sign::SecretKey) {
    sign::keypair_from_seed(&sign::Seed([1; 32]))
}

/// The controlled machine's signing keys.
pub fn host_keys() -> (sign::PublicKey, sign::SecretKey) {
    sign::keypair_from_seed(&sign::Seed([2; 32]))
}

/// An identity as the server or the host signs it.
pub fn signed_id_pk(id: &str, pk: &[u8], kx_version: u32, sk: &sign::SecretKey) -> Vec<u8> {
    let id_pk = IdPk { id: id.to_owned(), pk: pk.to_vec().into(), kx_version, ..Default::default() };
    sign::sign(&id_pk.write_to_bytes().unwrap(), sk)
}

/// A host's first message.
pub fn signed_id_message(pk: &[u8], kx_version: u32) -> Message {
    let mut msg = Message::new();
    let id = signed_id_pk(PEER_ID, pk, kx_version, &host_keys().1).into();
    msg.set_signed_id(SignedId { id, ..Default::default() });
    msg
}

/// A host that is not this version of RustDesk.
async fn other_host(s: &mut Stream, advertised: u32) -> ResultType<()> {
    let (pk, sk) = box_::gen_keypair();
    s.send(&signed_id_message(&pk.0, advertised)).await?;
    let Some(bytes) = s.next().await else { bail!("closed") };
    let Some(message_union::Union::PublicKey(theirs)) = Message::parse_from_bytes(&bytes?)?.union else {
        bail!("expected a public key")
    };
    let key = Encrypt::decode(&theirs.symmetric_value, &theirs.asymmetric_value, &sk)?;
    if theirs.kx_version != tcp::kx_version_for(advertised) {
        bail!("wrong pick");
    }
    let t = KxTranscript {
        initiator_pk: &theirs.asymmetric_value,
        responder_pk: &pk.0,
        advertised,
        picked: theirs.kx_version,
    };
    s.set_negotiated_key(key, false, &t)
}

/// A viewer that picks `picked` whatever the host offers.
async fn other_viewer(s: &mut Stream, picked: u32) -> ResultType<()> {
    let Some(bytes) = s.next().await else { bail!("closed") };
    let Some(message_union::Union::SignedId(si)) = Message::parse_from_bytes(&bytes?)?.union else {
        bail!("expected an identity")
    };
    let (_, their_pk, _, advertised) = decode_id_pk_dtls(&si.id, &host_keys().0)?;
    let (asymmetric_value, symmetric_value, key) = create_symmetric_key_msg(their_pk);
    let mut msg = Message::new();
    msg.set_public_key(PublicKey {
        asymmetric_value: asymmetric_value.clone(),
        symmetric_value,
        kx_version: picked,
        ..Default::default()
    });
    s.send(&msg).await?;
    let t = KxTranscript { initiator_pk: &asymmetric_value, responder_pk: &their_pk, advertised, picked };
    s.set_negotiated_key(key, true, &t)
}

/// The rendezvous server's half of its key exchange, as in the tests in RustDesk's common.rs.
mod server {
    use super::*;

    pub async fn exchange(s: &mut Stream, advertised: u32, signed: bool) -> ResultType<()> {
        match start(s, advertised, signed).await? {
            None => Ok(()),
            Some(_) => bail!("expected a key exchange"),
        }
    }

    /// Offers encryption. A client that ignores the offer goes on in the clear, and its first
    /// message is returned.
    pub async fn offer(s: &mut Stream) -> ResultType<Option<bytes::Bytes>> {
        start(s, 1, true).await
    }

    async fn start(s: &mut Stream, advertised: u32, signed: bool) -> ResultType<Option<bytes::Bytes>> {
        let (mut pk, sk) = box_::gen_keypair();
        let ex = if signed {
            pk.0[31] |= 0x80;
            signed_key_exchange(&pk, &server_keys().1, advertised)
        } else {
            KeyExchange { keys: vec![sign::sign(&pk.0, &server_keys().1).into()], ..Default::default() }
        };
        let mut msg = RendezvousMessage::new();
        msg.set_key_exchange(ex);
        s.send(&msg).await?;
        let Some(bytes) = s.next().await else { bail!("closed") };
        let bytes = bytes?.freeze();
        let Some(rendezvous_message::Union::KeyExchange(ex)) = RendezvousMessage::parse_from_bytes(&bytes)?.union else {
            return Ok(Some(bytes));
        };
        if ex.keys.len() != 2 || ex.version != tcp::kx_version_for(advertised) {
            bail!("wrong reply");
        }
        let key = Encrypt::decode(&ex.keys[1], &ex.keys[0], &sk)?;
        let t = KxTranscript { initiator_pk: &ex.keys[0], responder_pk: &pk.0, advertised, picked: ex.version };
        s.set_negotiated_key(key, false, &t)?;
        Ok(None)
    }
}

/// The server's public key as users enter it.
pub fn base_key() -> String {
    base64::Engine::encode(&base64::engine::general_purpose::STANDARD, server_keys().0)
}

async fn run(case: &str, s: &mut Stream) -> ResultType<()> {
    let key = base_key();
    let known = signed_id_pk(PEER_ID, &host_keys().0 .0, 0, &server_keys().1);
    match case {
        // RustDesk's own functions.
        "host" => identity_handshake(s, true).await,
        "viewer" => secure_connection(PEER_ID, known, &key, s).await.map(|_| ()),
        "viewer_without_identity" => secure_connection(PEER_ID, vec![], &key, s).await.map(|_| ()),
        "viewer_expecting_another_key" => {
            let other = signed_id_pk(PEER_ID, &server_keys().0 .0, 0, &server_keys().1);
            secure_connection(PEER_ID, other, &key, s).await.map(|_| ())
        }
        // Peers of other versions, built from RustDesk's parts.
        "host_v0" => other_host(s, 0).await,
        "host_v3" => other_host(s, 3).await,
        "viewer_v0" => other_viewer(s, 0).await,
        "viewer_v2" => other_viewer(s, 2).await,
        "server_v0" => server::exchange(s, 0, false).await,
        "server_v1" => server::exchange(s, 1, true).await,
        "server_v3" => server::exchange(s, 3, true).await,
        _ => unreachable!(),
    }
}

const CASES: &[&str] = &[
    "host",
    "viewer",
    "viewer_without_identity",
    "viewer_expecting_another_key",
    "host_v0",
    "host_v3",
    "viewer_v0",
    "viewer_v2",
    "server_v0",
    "server_v1",
    "server_v3",
];

#[tokio::main(flavor = "current_thread")]
async fn main() {
    sodiumoxide::init().unwrap();
    if std::env::args().nth(1).as_deref() == Some("vectors") {
        return vectors::print();
    }
    for case in CASES {
        let listener = tcp::new_listener("127.0.0.1:0", false).await.unwrap();
        println!("{case} {}", listener.local_addr().unwrap().port());
        tokio::spawn(async move {
            while let Ok((stream, addr)) = listener.accept().await {
                tokio::spawn(async move {
                    let mut s = Stream::from(stream, addr);
                    if let Err(e) = run(case, &mut s).await {
                        eprintln!("{case}: {e}");
                        return;
                    }
                    while s.is_secured() {
                        match s.next().await {
                            Some(Ok(bytes)) => s.send_raw(bytes.to_vec()).await.unwrap(),
                            Some(Err(e)) => return eprintln!("{case}: {e}"),
                            None => return,
                        }
                    }
                });
            }
        });
    }
    world::serve().await;
    visitor::serve().await;
    lan::serve();
    println!("ready");
    // Lives as long as the test that started it: ends when standard input closes.
    let _ = tokio::task::spawn_blocking(|| std::io::stdin().lines().map_while(Result::ok).for_each(|line| world::command(&line))).await;
    std::process::exit(0);
}
