//! Writes handshake/vectors_test.mbt: recorded handshakes. Every random value is fixed, so both sides' bytes can be compared.
use crate::*;
use bytes::{Bytes, BytesMut};
use tokio_util::codec::Encoder;

fn hex(bytes: &[u8]) -> String {
    bytes.iter().map(|b| format!("{b:02x}")).collect()
}

fn framed(payload: Vec<u8>) -> Vec<u8> {
    let mut out = BytesMut::new();
    bytes_codec::BytesCodec::new().encode(Bytes::from(payload), &mut out).unwrap();
    out.to_vec()
}

fn key_pair(fill: u8) -> (box_::PublicKey, box_::SecretKey) {
    let sk = box_::SecretKey([fill; 32]);
    (sk.public_key(), sk)
}

const VIEWER_SECRET: u8 = 0x31;
const HOST_SECRET: u8 = 0x42;
const STREAM_KEY: u8 = 0x53;

fn cipher(initiator: bool, responder_pk: &box_::PublicKey, advertised: u32, picked: u32) -> Encrypt {
    let key = secretbox::Key([STREAM_KEY; 32]);
    if picked == 0 {
        return Encrypt::new(key);
    }
    let initiator_pk = key_pair(VIEWER_SECRET).0 .0;
    let t = KxTranscript { initiator_pk: &initiator_pk, responder_pk: &responder_pk.0, advertised, picked };
    Encrypt::new_split(key, initiator, &t).unwrap()
}

/// The handshake's two messages, then the first two frames each side sends once encrypted.
fn row(kind: &str, first: Vec<u8>, reply: Vec<u8>, responder_pk: &box_::PublicKey, advertised: u32, picked: u32) {
    let frames = |initiator| {
        let mut c = cipher(initiator, responder_pk, advertised, picked);
        let who = if initiator { "initiator" } else { "responder" };
        let mut out = framed(c.enc(format!("hello from the {who}").as_bytes()));
        out.extend(framed(c.enc(&[b'x'; 100])));
        hex(&out)
    };
    println!("  {{\n    kind: \"{kind}\",\n    advertised: {advertised},\n    picked: {picked},");
    println!("    first: \"{}\",\n    reply: \"{}\",", hex(&first), hex(&reply));
    println!("    from_initiator: \"{}\",\n    from_responder: \"{}\",\n  }},", frames(true), frames(false));
}

fn sealed_key(to: &box_::PublicKey) -> (Vec<u8>, Vec<u8>) {
    let (pk, sk) = key_pair(VIEWER_SECRET);
    let nonce = box_::Nonce([0; box_::NONCEBYTES]);
    (pk.0.to_vec(), box_::seal(&[STREAM_KEY; 32], &nonce, to, &sk))
}

fn exchange(ex: KeyExchange) -> Vec<u8> {
    let mut msg = RendezvousMessage::new();
    msg.set_key_exchange(ex);
    msg.write_to_bytes().unwrap()
}

pub fn print() {
    let (host_pk, _) = key_pair(HOST_SECRET);
    println!("///|\n/// Written by `oracle vectors`; see oracle/src/vectors.rs.");
    println!("let handshakes : Array[Recorded] = [");
    for (advertised, picked) in [(0, 0), (1, 1), (3, 1), (1, 0)] {
        let (asymmetric_value, symmetric_value) = sealed_key(&host_pk);
        let mut reply = Message::new();
        reply.set_public_key(PublicKey {
            asymmetric_value: asymmetric_value.into(),
            symmetric_value: symmetric_value.into(),
            kx_version: picked,
            ..Default::default()
        });
        let first = signed_id_message(&host_pk.0, advertised).write_to_bytes().unwrap();
        row("peer", first, reply.write_to_bytes().unwrap(), &host_pk, advertised, picked);
    }

    let (_, sk) = server_keys();
    let mut marked_pk = host_pk;
    marked_pk.0[31] |= 0x80;
    for (advertised, signed) in [(0, false), (1, true), (3, true)] {
        let pk = if signed { marked_pk } else { host_pk };
        let ex = if signed {
            signed_key_exchange(&pk, &sk, advertised)
        } else {
            KeyExchange { keys: vec![sign::sign(&pk.0, &sk).into()], ..Default::default() }
        };
        let (ours, sealed) = sealed_key(&pk);
        let picked = tcp::kx_version_for(advertised);
        let reply = KeyExchange { keys: vec![ours.into(), sealed.into()], version: picked, ..Default::default() };
        row("server", exchange(ex), exchange(reply), &pk, advertised, picked);
    }

    println!("]\n\n///|\n/// Rendezvous key exchanges that must be refused.\nlet refused : Array[(String, String)] = [");
    // The tampered exchanges RustDesk's own tests refuse.
    let (_, other_sk) = sign::keypair_from_seed(&sign::Seed([9; 32]));
    let good = || signed_key_exchange(&marked_pk, &sk, 1);
    let bad = |name: &str, change: &dyn Fn(&mut KeyExchange)| {
        let mut ex = good();
        change(&mut ex);
        println!("  (\"{name}\", \"{}\"),", hex(&exchange(ex)));
    };
    bad("missing_signature", &|ex| ex.signed_params = Bytes::new());
    bad("stripped_version_and_signature", &|ex| {
        ex.signed_params = Bytes::new();
        ex.version = 0;
    });
    bad("cleared_marker_and_stripped_fields", &|ex| {
        let mut signed_pk = ex.keys[0].to_vec();
        *signed_pk.last_mut().unwrap() &= 0x7f;
        ex.keys[0] = signed_pk.into();
        ex.signed_params = Bytes::new();
        ex.version = 0;
    });
    bad("lowered_version", &|ex| ex.version = 0);
    bad("raised_version", &|ex| ex.version = 2);
    bad("replaced_public_key", &|ex| ex.keys[0] = sign::sign(&key_pair(7).0 .0, &sk).into());
    bad("invalid_signature", &|ex| {
        let mut signed = ex.signed_params.to_vec();
        signed[0] ^= 1;
        ex.signed_params = signed.into();
    });
    bad("wrong_signer", &|ex| ex.signed_params = signed_key_exchange(&marked_pk, &other_sk, 1).signed_params);
    bad("unstructured_payload", &|ex| {
        let mut payload = marked_pk.0.to_vec();
        payload.extend_from_slice(&1u32.to_le_bytes());
        ex.signed_params = sign::sign(&payload, &sk).into();
    });
    bad("undomained_params", &|ex| {
        let params = KxParams { pk: marked_pk.0.to_vec().into(), version: 1, ..Default::default() };
        ex.signed_params = sign::sign(&params.write_to_bytes().unwrap(), &sk).into();
    });
    bad("signed_id_pk_as_params", &|ex| {
        let mut pk = [0x2au8; 32];
        pk[30] = 0xc2;
        pk[31] = 0xaa;
        ex.keys[0] = sign::sign(&pk, &sk).into();
        ex.version = 0;
        ex.signed_params = signed_id_pk(std::str::from_utf8(&pk).unwrap(), &[7; 32], 0, &sk).into();
    });
    bad("no_keys", &|ex| ex.keys.clear());
    bad("short_key", &|ex| ex.keys[0] = sign::sign(&[1; 31], &sk).into());
    bad("low_order_key", &|ex| {
        ex.keys[0] = sign::sign(&[0; 32], &sk).into();
        ex.signed_params = Bytes::new();
        ex.version = 0;
    });
    println!("]");
}
