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
    let connection = read("src/server/connection.rs");
    out += "impl Connection {\n";
    for signature in ["fn verify_h1(", "fn validate_password_plain("] {
        out += &function(&connection, signature);
    }
    out += "}\n";
    let dir = env::var("OUT_DIR").unwrap();
    fs::write(Path::new(&dir).join("rustdesk.rs"), out).unwrap();
    for file in ["bytes_codec", "tcp", "stream"] {
        println!("cargo:rerun-if-changed={ROOT}/libs/hbb_common/src/{file}.rs");
    }
}
