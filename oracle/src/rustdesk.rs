//! RustDesk's handshake and password functions, copied word for word by build.rs.
#![allow(dead_code)]
use crate::shims::{constant_time_eq, Sha256};
use crate::{config, config::Config, log, message::*, rendezvous::*, stream::Stream, tcp, timeout, ResultType};
use anyhow::{anyhow, bail, Context};
use bytes::Bytes;
use protobuf::Message as _;
use sodiumoxide::crypto::{box_, secretbox, sign};
use std::{
    net::{IpAddr, Ipv4Addr, SocketAddr, SocketAddrV4},
    time::{Duration, SystemTime, UNIX_EPOCH},
};

const READ_TIMEOUT: u64 = 18_000;
const CONNECT_TIMEOUT: u64 = 18_000;

/// The part of RustDesk's `Connection` that its password check reads.
pub struct Connection {
    pub hash: Hash,
    pub lr: LoginRequest,
}

/// Addresses as rendezvous servers pass them on.
pub struct AddrMangle;

include!(concat!(env!("OUT_DIR"), "/rustdesk.rs"));
