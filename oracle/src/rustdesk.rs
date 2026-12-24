//! RustDesk's handshake functions, copied word for word by build.rs.
#![allow(dead_code)]
use crate::{config, config::Config, log, message::*, rendezvous::*, stream::Stream, tcp, timeout, ResultType};
use anyhow::{anyhow, bail, Context};
use bytes::Bytes;
use protobuf::Message as _;
use sodiumoxide::crypto::{box_, secretbox, sign};

const READ_TIMEOUT: u64 = 18_000;
const CONNECT_TIMEOUT: u64 = 18_000;

include!(concat!(env!("OUT_DIR"), "/rustdesk.rs"));
