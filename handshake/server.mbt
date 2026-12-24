///|
/// Prefix of the parameters a rendezvous server signs, which keeps them apart
/// from the other messages it signs with the same key.
const PARAMS_DOMAIN : Bytes = b"rdkx-params"

///|
/// Checks that the server signed the version and key it sent. Without this,
/// someone in between could lower the version.
fn check_parameters(
  exchange : @proto.KeyExchange,
  server_pk : Bytes,
  server_key : BytesView,
) -> Unit raise HandshakeError {
  let signed = open_signed(exchange.signed_params, server_key) catch {
    BadKey => raise BadKey
    _ => raise BadParameters
  }
  guard signed.has_prefix(PARAMS_DOMAIN) else { raise BadParameters }
  let params : @proto.KxParams = parse(signed[PARAMS_DOMAIN.length():]) catch {
    _ => raise BadParameters
  }
  guard params.pk == server_pk && params.version == exchange.version else {
    raise BadParameters
  }
}

///|
/// Answers a rendezvous server's key exchange. Send the returned bytes
/// unencrypted, then use the cipher for everything after. Raises `Unexpected`
/// for a server too old to offer the exchange; the message is then an ordinary
/// one that the caller may still use.
pub fn server_reply(
  message : BytesView,
  server_key~ : BytesView,
  random~ : Random = system_random,
) -> (Bytes, @wire.Cipher) raise HandshakeError {
  let message : @proto.RendezvousMessage = parse(message)
  guard message.union is KeyExchange(exchange) else { raise Unexpected }
  guard exchange.keys is [signed_pk] else { raise Unexpected }
  let server_pk = open_signed(signed_pk, server_key).to_owned()
  guard server_pk.length() == 32 else { raise BadKey }
  // X25519 ignores the top bit of the key, so servers use it to say that signed
  // parameters must follow. It stays set in the transcript.
  if (server_pk[31] & b'\x80') != b'\x00' || exchange.signed_params.length() > 0 {
    check_parameters(exchange, server_pk, server_key)
  }
  let ours = seal_new_key(server_pk, exchange.version, random)
  let reply = @proto.RendezvousMessage(
    union=@proto.RendezvousMessage_Union::KeyExchange(
      @proto.KeyExchange([ours.public_key, ours.sealed_key], ours.picked, b""),
    ),
  )
  (encode(reply), ours.cipher)
}
