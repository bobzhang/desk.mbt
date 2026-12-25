//! RustDesk's search for machines in the network, from both sides, copied from its `lan.rs` by
//! build.rs. The one change: it stays on this machine, instead of asking the whole network.
//!
//! The listener's port shows as `nearby <port>`. `visit nearby <port>` on standard input
//! searches for machines that listen on that port, and prints
//! `visit nearby <id> <hostname> <platform> <address>` for each, then `visit nearby-done`.
#![allow(dead_code)]
use crate::{allow_err, bail, config::{self, Config}, log, rendezvous::*, world::tell, ResultType};
use protobuf::Message as _;
use std::{
    collections::HashMap,
    net::{IpAddr, SocketAddr, ToSocketAddrs, UdpSocket},
    sync::{
        atomic::{AtomicU16, Ordering},
        Arc,
    },
};
use tokio::{sync::mpsc::channel, time::Instant};

type Message = RendezvousMessage;

/// RustDesk's limits on what it believes.
mod discovery {
    use crate::wol;
    include!(concat!(env!("OUT_DIR"), "/discovery.rs"));
}
include!(concat!(env!("OUT_DIR"), "/lan.rs"));

static ASKED: AtomicU16 = AtomicU16::new(0);
static ANSWERING: AtomicU16 = AtomicU16::new(0);

fn get_listening_port() -> u16 {
    ANSWERING.load(Ordering::SeqCst)
}

fn get_broadcast_port() -> u16 {
    ASKED.load(Ordering::SeqCst)
}

/// This machine's only interface here.
mod default_net {
    use std::net::{Ipv4Addr, Ipv6Addr};
    pub struct Mac;
    impl Mac {
        pub fn address(&self) -> String {
            "02:00:00:00:00:01".into()
        }
    }
    pub struct Net<T> {
        pub addr: T,
        pub netmask: T,
    }
    pub struct Interface {
        pub ipv4: Vec<Net<Ipv4Addr>>,
        pub ipv6: Vec<Net<Ipv6Addr>>,
        pub mac_addr: Option<Mac>,
    }
    pub fn get_interfaces() -> Vec<Interface> {
        let net = Net { addr: Ipv4Addr::LOCALHOST, netmask: Ipv4Addr::new(255, 0, 0, 0) };
        vec![Interface { ipv4: vec![net], ipv6: vec![], mac_addr: Some(Mac) }]
    }
}

mod whoami {
    pub fn platform() -> &'static str {
        "Linux"
    }
}

pub fn serve() {
    let free = UdpSocket::bind("127.0.0.1:0").unwrap().local_addr().unwrap().port();
    ANSWERING.store(free, Ordering::SeqCst);
    println!("nearby {free}");
    std::thread::spawn(|| {
        if let Err(e) = start_listening() {
            eprintln!("nearby: {e}");
        }
    });
}

/// As RustDesk's `discover`, with less patience and without its cache.
pub async fn search(port: u16) -> ResultType<()> {
    ASKED.store(port, Ordering::SeqCst);
    let socket = UdpSocket::bind("127.0.0.1:0")?;
    let sockets = BroadcastSockets { sockets: vec![socket], local_macs: HashMap::new() };
    send_query(&sockets)?;
    let deadline = Instant::now() + std::time::Duration::from_millis(700);
    let (tx, mut rx) = channel(discovery::MAX_PEERS);
    let scan = Arc::new(discovery::Scan::new(deadline, tx, sockets.local_macs));
    for socket in sockets.sockets {
        let scan = scan.clone();
        std::thread::spawn(move || wait_response(socket, Some(std::time::Duration::from_millis(10)), scan));
    }
    drop(scan);
    while let Some(peer) = rx.recv().await {
        let address = peer.ip_mac.keys().next().cloned().unwrap_or_default();
        tell(&format!("visit nearby {} {} {} {address}", peer.id, peer.hostname, peer.platform.replace(' ', "_")));
    }
    tell("visit nearby-done");
    Ok(())
}
