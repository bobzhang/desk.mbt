///|
/// Whom we were talking to when a connection failed.
#derive(Debug, Eq)
pub(all) enum Stage {
  Rendezvous
  /// The relay, until the peer's first message comes through it.
  Relay
  Peer
}

///|
/// Why a connection goes through the relay.
pub(all) enum Detour {
  /// The peer went there by itself, because of its own settings or the server's.
  PeerWent
  /// The peer's router gives it another port for everyone it talks to.
  PeerRouter
  /// The peer named an address in its network, which is not ours.
  OtherNetwork
  /// Nobody can come to the address that the server has seen, or we cannot go
  /// there from our port.
  NoWay
  /// The peer said that it waits in our network, but it was not reached.
  NotReachedNearby(NetError)
  /// Nobody came through the routers in time.
  NotLetThrough
  /// Somebody was there, but not the peer.
  NotPeer(NetError)
}

///|
/// Why a connection failed. Cancelling the task raises the runtime's own signal
/// instead, never one of these.
#derive(Debug, Eq)
pub(all) suberror NetError {
  /// Not a host, or a host and a port.
  BadAddress(String)
  /// The configured server key is not 32 bytes in base64.
  BadServerKey
  /// The server does not know this ID.
  IdNotFound
  /// Another machine has registered this ID.
  IdTaken
  /// The server knows the ID but has not heard from it lately.
  Offline
  /// The server uses another key than the configured one.
  KeyMismatch
  LicenceOveruse
  /// The server or the peer said no, and why.
  Refused(String)
  Timeout(Stage)
  /// The other side closed the connection, or we did while sending.
  Closed(Stage)
  /// The system's reason, for example that nothing listens on that port.
  Failed(Stage, String)
  /// The connection would be unencrypted, which the caller did not allow.
  NotEncrypted
  /// The server or the peer could not prove who it is.
  Unverified(@handshake.HandshakeError)
  /// This is not the machine that had the ID before.
  OtherIdentity
  /// A message that does not parse or decrypt, or that is too long.
  Protocol(Stage, String)
}
