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
        /// Nothing is set.
        pub fn get_option(_: &str) -> String {
            String::new()
        }
    }
    /// As RustDesk reads its `enable-` options: on unless switched off.
    pub fn option2bool(_: &str, value: &str) -> bool {
        value != "N"
    }
    #[derive(Debug, Default, Clone)]
    pub struct DiscoveryPeer {
        pub id: String,
        pub username: String,
        pub hostname: String,
        pub platform: String,
        pub online: bool,
        pub ip_mac: std::collections::HashMap<String, String>,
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
#[macro_export]
macro_rules! allow_err {
    ($e:expr) => {{ let _ = $e; }};
}
#[macro_export]
macro_rules! throttled_log {
    ($interval:expr, $level:ident, $($arg:tt)*) => {{ let _ = ($interval, format!($($arg)*)); }};
}
pub fn whoami_hostname() -> String {
    "oracle".into()
}
pub mod platform {
    pub fn get_active_username() -> String {
        "tester".into()
    }
}
pub mod wol {
    #[derive(Clone, Copy, PartialEq)]
    pub struct MacAddr([u8; 6]);
    impl std::str::FromStr for MacAddr {
        type Err = ();
        fn from_str(text: &str) -> Result<Self, ()> {
            let bytes: Vec<_> = text.split(':').map_while(|part| u8::from_str_radix(part, 16).ok()).collect();
            bytes.try_into().map(Self).map_err(|_| ())
        }
    }
}
pub mod log {
    pub use crate::quiet as trace;
    pub use crate::quiet as debug;
    pub use crate::quiet as error;
    pub use crate::quiet as info;
    pub use crate::quiet as warn;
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

/// Where a file login starts. The test names the folder in the environment, and `world` lets
/// nobody out of it.
impl config::Config {
    pub fn get_home() -> std::path::PathBuf {
        std::env::var_os("ORACLE_FILES").map(Into::into).expect("ORACLE_FILES is not set")
    }
}

pub fn get_version_number(version: &str) -> i64 {
    let (version, patch) = version.split_once('-').unwrap_or((version, "0"));
    let parts: Vec<i64> = version.split('.').map(|part| part.parse().unwrap_or(0)).collect();
    let last = parts.last().copied().unwrap_or(0);
    parts.iter().fold(0, |n, part| n * 1000 + part) + last * 9 + patch.parse::<i64>().unwrap_or(0)
}

/// Sets a file's time through the standard library.
pub mod filetime {
    pub struct FileTime(std::time::SystemTime);
    impl FileTime {
        pub fn from_unix_time(seconds: i64, _: u32) -> Self {
            Self(std::time::UNIX_EPOCH + std::time::Duration::from_secs(seconds.max(0) as u64))
        }
    }
    pub fn set_file_mtime(path: impl AsRef<std::path::Path>, time: FileTime) -> std::io::Result<()> {
        std::fs::File::options().write(true).open(path)?.set_modified(time.0)
    }
}

/// The one JSON object that matters here: what RustDesk keeps beside an unfinished file.
pub mod serde_json {
    use crate::fs::FileDigest;
    use anyhow::anyhow;
    pub fn to_string(digest: &FileDigest) -> crate::ResultType<String> {
        Ok(format!(r#"{{"size":{},"modified":{}}}"#, digest.size, digest.modified))
    }
    pub trait Read: Sized {
        fn read(text: &str) -> crate::ResultType<Self>;
    }
    impl Read for FileDigest {
        fn read(text: &str) -> crate::ResultType<Self> {
            let field = |name: &str| -> crate::ResultType<u64> {
                let (_, rest) = text.split_once(&format!("\"{name}\":")).ok_or_else(|| anyhow!("no {name}"))?;
                Ok(rest.split([',', '}']).next().unwrap_or("").trim().parse()?)
            };
            Ok(Self { size: field("size")?, modified: field("modified")? })
        }
    }
    pub fn from_str<T: Read>(text: &str) -> crate::ResultType<T> {
        T::read(text)
    }
}
#[macro_export]
macro_rules! json {
    ($digest:expr) => {
        $crate::serde_json::to_string(&$digest).unwrap()
    };
}

/// RustDesk's `compress.rs` over the same C library, which it reaches through a crate.
pub mod compress {
    use std::ffi::c_void;
    const LEVEL: i32 = 3;
    const MAX_DECOMPRESSED_SIZE: usize = 256 * 1024 * 1024;

    #[repr(C)]
    struct Buffer {
        data: *mut c_void,
        size: usize,
        at: usize,
    }
    extern "C" {
        fn ZSTD_compressBound(size: usize) -> usize;
        fn ZSTD_compress(to: *mut c_void, room: usize, from: *const c_void, size: usize, level: i32) -> usize;
        fn ZSTD_isError(code: usize) -> u32;
        fn ZSTD_createDStream() -> *mut c_void;
        fn ZSTD_freeDStream(stream: *mut c_void) -> usize;
        fn ZSTD_decompressStream(stream: *mut c_void, out: *mut Buffer, input: *mut Buffer) -> usize;
    }

    pub fn compress(data: &[u8]) -> Vec<u8> {
        unsafe {
            let mut out = vec![0; ZSTD_compressBound(data.len())];
            let size = ZSTD_compress(out.as_mut_ptr().cast(), out.len(), data.as_ptr().cast(), data.len(), LEVEL);
            out.truncate(if ZSTD_isError(size) == 0 { size } else { 0 });
            out
        }
    }

    /// Nothing for damaged data, like RustDesk's.
    pub fn decompress(data: &[u8]) -> Vec<u8> {
        let mut all = Vec::new();
        let mut part = vec![0u8; 128 * 1024];
        let mut input = Buffer { data: data.as_ptr() as *mut _, size: data.len(), at: 0 };
        unsafe {
            let stream = ZSTD_createDStream();
            loop {
                let mut out = Buffer { data: part.as_mut_ptr().cast(), size: part.len(), at: 0 };
                let left = ZSTD_decompressStream(stream, &mut out, &mut input);
                all.extend_from_slice(&part[..out.at]);
                let stuck = out.at == 0 && input.at == input.size;
                if ZSTD_isError(left) != 0 || (left != 0 && stuck) || all.len() > MAX_DECOMPRESSED_SIZE {
                    all.clear();
                    break;
                }
                if left == 0 && input.at == input.size {
                    break;
                }
            }
            ZSTD_freeDStream(stream);
        }
        all
    }
}
