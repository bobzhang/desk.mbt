///|
/// Why a handshake stopped. None of these lets the connection go on: RustDesk
/// carries on unencrypted after most of them, and we do so only when the caller
/// decides to, after `PlaintextRequested` or with `decline_encryption`.
#derive(Debug, Eq)
pub(all) suberror HandshakeError {
  /// The message does not parse.
  Malformed
  /// A valid message, but not the one that belongs here.
  Unexpected
  /// A signature does not match the key it should be from.
  BadSignature
  /// The signature is good but belongs to another ID.
  WrongPeer(String)
  /// A key has the wrong length or is one that gives no secrecy.
  BadKey
  /// The signed parameters are missing or disagree with the message.
  BadParameters
  /// The sealed key does not open.
  BadSeal
  /// The viewer picked a version we did not offer.
  UnofferedVersion(UInt32)
  /// The viewer could not verify us and asks to go on unencrypted.
  PlaintextRequested
  /// The system gave us no random bytes.
  NoEntropy
}

///|
/// Gives `n` unpredictable bytes. Tests pass a fixed source.
pub type Random = (Int32) -> Bytes raise HandshakeError

///|
pub fn system_random(n : Int32) -> Bytes raise HandshakeError {
  match @env.rand(n) {
    Some(bytes) => bytes
    None => raise NoEntropy
  }
}

///|
let zero_nonce : Bytes = Bytes::make(24, b'\x00')

///|
fn[M : @lib.Read] parse(bytes : BytesView) -> M raise HandshakeError {
  @proto.decode(bytes) catch {
    _ => raise Malformed
  }
}

///|
fn[M : @lib.Write] encode(message : M) -> Bytes {
  @proto.encode(message) catch {
    // Writing to memory does not fail.
    _ => abort("unreachable")
  }
}

///|
/// Opens libsodium's `crypto_sign` format: a 64-byte signature, then the message.
fn open_signed(
  signed : BytesView,
  key : BytesView,
) -> BytesView raise HandshakeError {
  guard signed.length() >= 64 else { raise BadSignature }
  let key = @ed25519.PublicKey::from_bytes(key) catch { _ => raise BadKey }
  guard key.verify(signed[64:], signature=signed[:64]) else {
    raise BadSignature
  }
  signed[64:]
}

///|
/// Checks an identity: who has which key, signed by someone we already trust.
fn open_identity(
  signed : BytesView,
  signer : BytesView,
  id : String,
) -> @proto.IdPk raise HandshakeError {
  let identity : @proto.IdPk = parse(open_signed(signed, signer))
  guard identity.id == id else { raise WrongPeer(identity.id) }
  guard identity.pk.length() == 32 else { raise BadKey }
  identity
}

///|
priv struct EphemeralKey {
  secret : Bytes
  public_key : Bytes
}

///|
fn ephemeral_key(random : Random) -> EphemeralKey raise HandshakeError {
  let secret = random(32)
  let key = @ecdh.PrivateKey::from_bytes(X25519, secret) catch {
    _ => raise BadKey
  }
  { secret, public_key: key.public_key().to_bytes(), }
}

///|
fn EphemeralKey::shared_with(
  self : EphemeralKey,
  their_public : BytesView,
) -> Bytes raise HandshakeError {
  @crypto.box_key(their_public~, our_secret=self.secret) catch {
    _ => raise BadKey
  }
}

///|
/// The initiator's side of the exchange.
priv struct SealedKey {
  public_key : Bytes
  sealed_key : Bytes
  picked : UInt32
  cipher : @wire.Cipher
}

///|
/// Makes a new stream key and seals it to the responder.
fn seal_new_key(
  responder_pk : Bytes,
  advertised : UInt32,
  random : Random,
) -> SealedKey raise HandshakeError {
  let ours = ephemeral_key(random)
  let shared = ours.shared_with(responder_pk)
  let key = random(32)
  let sealed_key = @crypto.secretbox_seal(key, nonce=zero_nonce, key=shared) catch {
    _ => raise BadKey
  }
  let picked = @wire.kx_version_for(advertised)
  let cipher = @wire.Cipher(key, Initiator, {
    initiator_pk: ours.public_key,
    responder_pk,
    advertised,
    picked,
  }) catch {
    _ => raise BadKey
  }
  { public_key: ours.public_key, sealed_key, picked, cipher, }
}
