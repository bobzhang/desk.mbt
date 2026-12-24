///|
/// The newest key exchange version we speak. Version 0 uses one key for both
/// directions; version 1 derives a key for each and binds the handshake into them.
pub const KX_VERSION_LATEST : UInt32 = 1

///|
/// The version to run with a peer that advertised `advertised`.
pub fn kx_version_for(advertised : UInt32) -> UInt32 {
  advertised.min(KX_VERSION_LATEST)
}

///|
/// The initiator is the side that sent the sealed key: the viewer, or the client
/// of a rendezvous server.
pub(all) enum Role {
  Initiator
  Responder
}

///|
/// What both sides saw during the key exchange, each from its own end.
pub(all) struct Transcript {
  /// Public keys exactly as they were sent, never re-encoded.
  initiator_pk : Bytes
  responder_pk : Bytes
  /// The version the responder advertised.
  advertised : UInt32
  /// The version the initiator picked.
  picked : UInt32
}

///|
#derive(Debug, Eq)
pub(all) suberror CipherError {
  /// A message did not decrypt. The stream must be closed.
  Forged
  UnknownVersion(UInt32)
  BadLength
}

///|
/// The keys and message counters of one encrypted connection.
struct Cipher {
  send_key : Bytes
  receive_key : Bytes
  mut sent : UInt64
  mut received : UInt64
}

///|
fn direction_key(key : Bytes, direction : Byte, t : Transcript) -> Bytes raise {
  let data = @buffer.Buffer()
  data
  ..write_bytesview(b"rdkx-spl")
  ..write_byte(direction)
  ..write_uint_le(t.advertised)
  ..write_uint_le(t.picked)
  ..write_bytesview(t.initiator_pk)
  .write_bytesview(t.responder_pk)
  @crypto.blake2b_256(data.to_bytes(), key~)
}

///|
pub fn Cipher::Cipher(
  key : Bytes,
  role : Role,
  transcript : Transcript,
) -> Cipher raise CipherError {
  guard key.length() == 32 &&
    transcript.initiator_pk.length() == 32 &&
    transcript.responder_pk.length() == 32 else {
    raise BadLength
  }
  let (send_key, receive_key) = match transcript.picked {
    0 => (key, key)
    1 => {
      let initiator = direction_key(key, 1, transcript) catch {
        _ => raise BadLength
      }
      let responder = direction_key(key, 2, transcript) catch {
        _ => raise BadLength
      }
      match role {
        Initiator => (initiator, responder)
        Responder => (responder, initiator)
      }
    }
    v => raise UnknownVersion(v)
  }
  { send_key, receive_key, sent: 0, received: 0, }
}

///|
fn nonce(counter : UInt64) -> Bytes {
  Bytes::makei(24, i => {
    if i < 8 {
      (counter >> (8 * i)).to_byte()
    } else {
      b'\x00'
    }
  })
}

///|
pub fn Cipher::seal(self : Cipher, message : BytesView) -> Bytes {
  // Counted before use: the first message has number 1.
  self.sent += 1
  @crypto.secretbox_seal(message, nonce=nonce(self.sent), key=self.send_key) catch {
    // The key and nonce always have the right length.
    _ => abort("unreachable")
  }
}

///|
/// Payloads of one byte or less pass through unencrypted and uncounted, as in
/// RustDesk, so a caller must not trust their content.
pub fn Cipher::open(self : Cipher, payload : Bytes) -> Bytes raise CipherError {
  guard payload.length() > 1 else { return payload }
  self.received += 1
  @crypto.secretbox_open(
    payload,
    nonce=nonce(self.received),
    key=self.receive_key,
  ) catch {
    _ => raise Forged
  }
}
