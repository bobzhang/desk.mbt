//! Brings RustDesk's own code into this program: the protobuf types, and the handshake
//! functions copied word for word out of its much larger source files.
use std::{env, fs, path::Path};

const ROOT: &str = concat!(env!("CARGO_MANIFEST_DIR"), "/../.repos/rustdesk");

/// The text of a function, from its signature to its closing brace.
fn function(source: &str, signature: &str) -> String {
    let start = source.find(signature).unwrap_or_else(|| panic!("no `{signature}`"));
    let line = source[..start].rfind('\n').map_or(0, |i| i + 1);
    let indent: String = source[line..].chars().take_while(|c| *c == ' ').collect();
    let close = format!("\n{indent}}}\n");
    let end = start + source[start..].find(&close).expect("no end") + close.len();
    // Private functions are made visible to this program; the rest is untouched.
    let visibility = if signature.starts_with("pub ") { "" } else { "pub " };
    format!("{visibility}{}", &source[start..end])
}

/// The one-line constants with this in their names.
fn constants(source: &str, name: &str) -> String {
    let lines: Vec<_> = source.lines().filter(|l| l.starts_with("const ") && l.contains(name)).collect();
    lines.join("\n")
}

/// Leaves out what only serves to write settings and logs as JSON: those crates are not here.
fn without_serde(source: &str) -> String {
    let mut out = String::new();
    for line in source.lines() {
        if line.trim_start().starts_with("#[serde") || line.starts_with("use serde_") {
            continue;
        }
        out += &line.replace("Serialize, Deserialize, ", "").replace("Serialize, ", "");
        out += "\n";
    }
    out
}

/// RustDesk's file transfer. Reading, writing, resuming and checking are untouched.
fn files(source: &str, download: &str) -> String {
    let mut out = without_serde(source);
    for (signature, instead) in [
        ("impl serde::Serialize for DataSource {", ""),
        ("pub fn serialize_transfer_jobs(", ""),
        (
            "pub fn serialize_transfer_job(",
            "pub fn serialize_transfer_job(_: &TransferJob, _: bool, _: bool, _: &str) -> String {\n    String::new()\n}\n",
        ),
    ] {
        let start = out.find(signature).unwrap_or_else(|| panic!("no `{signature}`"));
        let end = start + out[start..].find("\n}\n").expect("no end") + 3;
        out.replace_range(start..end, instead);
    }
    let module = "pub mod download;";
    assert!(out.contains(module));
    out = out.replace(module, &format!("pub mod download {{\nuse crate::{{filetime, serde_json}};\n{download}}}"));
    format!("use crate::{{filetime, json, log, serde_json}};\n{out}")
}

fn main() {
    let (message, rendezvous) = (format!("{ROOT}/libs/base/protos"), format!("{ROOT}/libs/hbb_common/protos"));
    protobuf_codegen::Codegen::new()
        .pure()
        .customize(protobuf_codegen::Customize::default().tokio_bytes(true))
        .includes([&message, &rendezvous])
        .input(format!("{message}/message.proto"))
        .input(format!("{rendezvous}/rendezvous.proto"))
        .cargo_out_dir("protos")
        .run_from_script();

    let read = |path: &str| {
        let path = format!("{ROOT}/{path}");
        println!("cargo:rerun-if-changed={path}");
        fs::read_to_string(path).unwrap()
    };
    let (common, client, server) = (read("src/common.rs"), read("src/client.rs"), read("src/server.rs"));
    let library = read("libs/hbb_common/src/lib.rs");
    let mut out = String::new();
    for signature in [
        "async fn key_exchange(",
        "fn get_pk(",
        "pub fn get_rs_pk(",
        "pub fn decode_id_pk(",
        "pub fn decode_id_pk_dtls(",
        "pub fn dtls_fingerprint_bound(",
        "pub fn create_symmetric_key_msg(",
        "fn signed_key_exchange(",
    ] {
        out += &function(&common, signature);
    }
    out += &function(&client, "async fn secure_connection(");
    out += &function(&server, "async fn identity_handshake(");
    for signature in ["pub fn is_ipv4_str(", "pub fn is_ipv6_str(", "pub fn is_ip_str(", "pub fn is_domain_port_str("] {
        out += &function(&library, signature);
    }
    out += &function(&library, "pub fn try_into_v4(");
    let mediator = read("src/rendezvous_mediator.rs");
    out += &format!("{}\n{}", constants(&mediator, "PUNCH_"), function(&mediator, "async fn punch_until<"));
    out += "impl AddrMangle {\n";
    for signature in ["pub fn encode(addr: SocketAddr", "pub fn decode(bytes: &[u8]"] {
        out += &function(&library, signature);
    }
    out += "}\n";
    let connection = read("src/server/connection.rs");
    out += "impl Connection {\n";
    for signature in ["fn verify_h1(", "fn validate_password_plain("] {
        out += &function(&connection, signature);
    }
    out += "}\n";
    let dir = env::var("OUT_DIR").unwrap();
    let lan = read("src/lan.rs");
    let mut nearby = String::new();
    for signature in [
        "fn start_listening(",
        "fn is_local_ping(",
        "fn get_mac(",
        "fn get_mac_by_ip(",
        "fn get_ipaddr_by_peer<",
        "struct BroadcastSockets {",
        "fn send_query(",
        "fn wait_response(",
    ] {
        nearby += &function(&lan, signature);
    }
    for (theirs, ours) in [
        // Nothing here may reach the network the test runs in.
        ("([0, 0, 0, 0], get_broadcast_port())", "([127, 0, 0, 1], get_listening_port())"),
        ("[255, 255, 255, 255]", "[127, 0, 0, 1]"),
    ] {
        assert_eq!(nearby.matches(theirs).count(), 1, "{theirs}");
        nearby = nearby.replace(theirs, ours);
    }
    fs::write(Path::new(&dir).join("lan.rs"), nearby).unwrap();
    let discovery = read("src/lan/discovery.rs");
    fs::write(Path::new(&dir).join("discovery.rs"), &discovery[..discovery.find("#[cfg(test)]").unwrap()]).unwrap();
    let id = format!("{}\n{}", constants(&common, "UNTRUSTED_PEER_ID"), function(&common, "pub fn is_valid_untrusted_peer_id("));
    fs::write(Path::new(&dir).join("common.rs"), id).unwrap();
    fs::write(Path::new(&dir).join("rustdesk.rs"), out).unwrap();
    fs::write(Path::new(&dir).join("fs.rs"), files(&read("libs/base/src/fs.rs"), &read("libs/base/src/fs/download.rs"))).unwrap();
    let mut out = String::new();
    let (manager, ipc) = (read("src/ui_cm_interface.rs"), read("src/ipc.rs"));
    out += &without_serde(&function(&ipc, "pub enum FS {"));
    for signature in [
        "async fn handle_fs(",
        "async fn start_read_job(",
        "async fn read_all_files(",
        "async fn read_empty_dirs(",
        "async fn read_dir(",
        "async fn handle_result<",
        "async fn remove_file(",
        "async fn create_dir(",
        "async fn rename_file(",
        "async fn remove_dir(",
        "fn send_raw(",
    ] {
        out += &function(&manager, signature);
    }
    fs::write(Path::new(&dir).join("manager.rs"), out).unwrap();
    // RustDesk compresses files with the same library.
    pkg_config::probe_library("libzstd").unwrap();
    for file in ["bytes_codec", "tcp", "stream"] {
        println!("cargo:rerun-if-changed={ROOT}/libs/hbb_common/src/{file}.rs");
    }
}
