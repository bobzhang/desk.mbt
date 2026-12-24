///|
/// Step 1 for a viewer: gets the peer's signing key from the identity that the
/// rendezvous server signed. An error here means the peer cannot be verified.
pub fn verify_peer(
  signed_id_pk : BytesView,
  server_key~ : BytesView,
  peer_id~ : String,
) -> Bytes raise HandshakeError {
  open_identity(signed_id_pk, server_key, peer_id).pk
}

///|
/// Step 2 for a viewer: answers the host's first message. Send the returned
/// bytes unencrypted, then use the cipher for everything after.
pub fn viewer_reply(
  message : BytesView,
  peer_id~ : String,
  peer_key~ : BytesView,
  random~ : Random = system_random,
) -> (Bytes, @wire.Cipher) raise HandshakeError {
  let message : @proto.Message = parse(message)
  guard message.union is SignedId(signed) else { raise Unexpected }
  let identity = open_identity(signed.id, peer_key, peer_id)
  let ours = seal_new_key(identity.pk, identity.kx_version, random)
  let reply = @proto.Message(
    union=@proto.Message_Union::PublicKey(
      @proto.PublicKey(ours.public_key, ours.sealed_key, ours.picked),
    ),
  )
  (encode(reply), ours.cipher)
}

///|
/// What a viewer sends in place of `viewer_reply` to go on unencrypted, which it
/// should do only when the user chose to for this connection.
pub fn decline_encryption() -> Bytes {
  encode(
    @proto.Message(
      union=@proto.Message_Union::PublicKey(@proto.PublicKey(b"", b"", 0)),
    ),
  )
}

///|
/// The host's side, between its first message and the viewer's answer.
struct Host {
  ours : EphemeralKey
}

///|
/// Step 1 for a host: returns the message to send first. `signing_seed` is the
/// first 32 bytes of the 64-byte secret key RustDesk stores.
pub fn Host::start(
  id~ : String,
  signing_seed~ : BytesView,
  random~ : Random = system_random,
) -> (Host, Bytes) raise HandshakeError {
  let signer = @ed25519.PrivateKey::from_seed(signing_seed) catch {
    _ => raise BadKey
  }
  let ours = ephemeral_key(random)
  let identity = encode(
    @proto.IdPk(id, ours.public_key, "", @wire.KX_VERSION_LATEST),
  )
  let signed = signer.sign(identity) + identity
  (
    { ours, },
    encode(
      @proto.Message(
        union=@proto.Message_Union::SignedId(@proto.SignedId(signed)),
      ),
    ),
  )
}

///|
/// Step 2 for a host: takes the viewer's answer and gives the cipher.
pub fn Host::finish(
  self : Host,
  message : BytesView,
) -> @wire.Cipher raise HandshakeError {
  let message : @proto.Message = parse(message)
  let theirs = match message.union {
    PublicKey(theirs) => theirs
    // RustDesk's viewer sends an empty message when it has no trusted identity.
    NotSet => raise PlaintextRequested
    _ => raise Unexpected
  }
  let their_public = theirs.asymmetric_value
  guard their_public.length() > 0 else { raise PlaintextRequested }
  guard their_public.length() == 32 else { raise BadKey }
  let key = @crypto.secretbox_open(
    theirs.symmetric_value,
    nonce=zero_nonce,
    key=self.ours.shared_with(their_public),
  ) catch {
    HandshakeError::BadKey => raise BadKey
    _ => raise BadSeal
  }
  guard theirs.kx_version <= @wire.KX_VERSION_LATEST else {
    raise UnofferedVersion(theirs.kx_version)
  }
  @wire.Cipher(key, Responder, {
    initiator_pk: their_public,
    responder_pk: self.ours.public_key,
    advertised: @wire.KX_VERSION_LATEST,
    picked: theirs.kx_version,
  }) catch {
    _ => raise BadKey
  }
}
