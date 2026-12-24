//! The few names RustDesk's code expects around it. Only values and plumbing live here;
//! nothing below frames, encrypts or decides anything.
use crate::ResultType;

pub mod config {
    pub const RS_PUB_KEY: &str = "";
    pub struct Socks5Server;
    pub struct Config;
    impl Config {
        pub fn get_any_listen_addr(_: bool) -> std::net::SocketAddr {
            ([0, 0, 0, 0], 0).into()
        }
        pub fn get_id() -> String {
            crate::PEER_ID.to_owned()
        }
        /// Secret key, public key.
        pub fn get_key_pair() -> (Vec<u8>, Vec<u8>) {
            let (pk, sk) = crate::host_keys();
            (sk.0.to_vec(), pk.0.to_vec())
        }
        pub fn set_key_confirmed(_: bool) {}
    }
}

pub mod proxy {
    use super::*;
    pub struct Proxy;
    impl Proxy {
        pub fn from_conf(_: &config::Socks5Server, _: Option<u64>) -> ResultType<Self> {
            unreachable!()
        }
        pub async fn connect<T>(&self, _: T, _: Option<std::net::SocketAddr>) -> ResultType<crate::tcp::FramedStream> {
            unreachable!()
        }
    }
}

/// `stream.rs` names a WebSocket transport. This one cannot be built, so TCP is all there is.
pub mod websocket {
    use super::*;
    use crate::tcp::KxTranscript;
    use bytes::{Bytes, BytesMut};
    use sodiumoxide::crypto::secretbox::Key;
    pub enum WsFramedStream {}
    #[rustfmt::skip]
    impl WsFramedStream {
        pub fn set_send_timeout(&mut self, _: u64) { match *self {} }
        pub fn set_raw(&mut self) { match *self {} }
        pub fn set_max_packet_length(&mut self, _: usize) { match *self {} }
        pub async fn send_bytes(&mut self, _: Bytes) -> ResultType<()> { match *self {} }
        pub async fn send_raw(&mut self, _: Vec<u8>) -> ResultType<()> { match *self {} }
        pub fn set_key(&mut self, _: Key) { match *self {} }
        pub fn set_key_split(&mut self, _: Key, _: bool, _: &KxTranscript<'_>) -> ResultType<()> { match *self {} }
        pub fn is_secured(&self) -> bool { match *self {} }
        pub async fn next_timeout(&mut self, _: u64) -> Option<Result<BytesMut, std::io::Error>> { match *self {} }
        pub async fn send(&mut self, _: &impl protobuf::Message) -> ResultType<()> { match *self {} }
        pub async fn next(&mut self) -> Option<Result<BytesMut, std::io::Error>> { match *self {} }
        pub fn local_addr(&self) -> std::net::SocketAddr { match *self {} }
    }
}

#[macro_export]
macro_rules! quiet {
    ($($arg:tt)*) => {{ let _ = format!($($arg)*); }};
}
pub mod log {
    pub use crate::quiet as error;
    pub use crate::quiet as info;
}

/// The `sha2` interface RustDesk uses, over libsodium.
pub struct Sha256(sodiumoxide::crypto::hash::sha256::State);
impl Sha256 {
    pub fn new() -> Self {
        Self(sodiumoxide::crypto::hash::sha256::State::new())
    }
    pub fn update(&mut self, data: impl AsRef<[u8]>) {
        self.0.update(data.as_ref())
    }
    pub fn finalize(self) -> [u8; 32] {
        self.0.finalize().0
    }
}
pub fn constant_time_eq(a: &[u8], b: &[u8]) -> bool {
    a.len() == b.len() && sodiumoxide::utils::memcmp(a, b)
}
