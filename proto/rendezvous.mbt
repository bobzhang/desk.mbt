///|
#derive(Eq, Debug)
pub(all) enum ConnType {
  DEFAULT_CONN
  FILE_TRANSFER
  PORT_FORWARD
  RDP
  VIEW_CAMERA
  TERMINAL
  Unknown(@lib.Enum)
}

///|
pub fn ConnType::to_enum(self : ConnType) -> @lib.Enum {
  match self {
    ConnType::DEFAULT_CONN => 0
    ConnType::FILE_TRANSFER => 1
    ConnType::PORT_FORWARD => 2
    ConnType::RDP => 3
    ConnType::VIEW_CAMERA => 4
    ConnType::TERMINAL => 5
    ConnType::Unknown(value) => value
  }
}

///|
pub fn ConnType::from_enum(i : @lib.Enum) -> ConnType {
  match i.0 {
    0 => ConnType::DEFAULT_CONN
    1 => ConnType::FILE_TRANSFER
    2 => ConnType::PORT_FORWARD
    3 => ConnType::RDP
    4 => ConnType::VIEW_CAMERA
    5 => ConnType::TERMINAL
    _ => ConnType::Unknown(i)
  }
}

///|
pub impl Default for ConnType with fn default() -> ConnType {
  ConnType::DEFAULT_CONN
}

///|
pub impl @lib.Sized for ConnType with fn size_of(self : ConnType) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend ConnType with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ConnType with Eq::{not_equal}

///|
pub extend ConnType with Debug::{to_repr}

///|
pub extend ConnType with Default::{default}

///|
pub extend ConnType with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) enum NatType {
  UNKNOWN_NAT
  ASYMMETRIC
  SYMMETRIC
  Unknown(@lib.Enum)
}

///|
pub fn NatType::to_enum(self : NatType) -> @lib.Enum {
  match self {
    NatType::UNKNOWN_NAT => 0
    NatType::ASYMMETRIC => 1
    NatType::SYMMETRIC => 2
    NatType::Unknown(value) => value
  }
}

///|
pub fn NatType::from_enum(i : @lib.Enum) -> NatType {
  match i.0 {
    0 => NatType::UNKNOWN_NAT
    1 => NatType::ASYMMETRIC
    2 => NatType::SYMMETRIC
    _ => NatType::Unknown(i)
  }
}

///|
pub impl Default for NatType with fn default() -> NatType {
  NatType::UNKNOWN_NAT
}

///|
pub impl @lib.Sized for NatType with fn size_of(self : NatType) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend NatType with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend NatType with Eq::{not_equal}

///|
pub extend NatType with Debug::{to_repr}

///|
pub extend NatType with Default::{default}

///|
pub extend NatType with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) struct IdPk {
  mut id : String
  mut pk : Bytes
  mut dtls_fingerprint : String
  mut kx_version : UInt32
}

///|
pub impl @lib.Sized for IdPk with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.id))
  }
  if self.pk != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.pk))
  }
  if self.dtls_fingerprint != Default::default() {
    size += @lib.size_of_length_delimited_field(
      3U,
      @lib.size_of(self.dtls_fingerprint),
    )
  }
  if self.kx_version != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.kx_version))
  }
  size
}

///|
pub impl Default for IdPk with fn default() -> IdPk {
  IdPk::{
    id: Default::default(),
    pk: Default::default(),
    dtls_fingerprint: Default::default(),
    kx_version: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn IdPk::IdPk(
  id : String,
  pk : Bytes,
  dtls_fingerprint : String,
  kx_version : UInt32,
) -> IdPk {
  IdPk::{ id, pk, dtls_fingerprint, kx_version, }
}

///|
pub impl @lib.Read for IdPk with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> IdPk raise {
  let msg : IdPk = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_string()
      (2, _) => msg.pk = reader |> @lib.read_bytes()
      (3, _) => msg.dtls_fingerprint = reader |> @lib.read_string()
      (4, _) => msg.kx_version = reader |> @lib.read_uint32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for IdPk with fn write(self : IdPk, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.id)
  }
  if self.pk != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_bytes(self.pk)
  }
  if self.dtls_fingerprint != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.dtls_fingerprint)
  }
  if self.kx_version != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_uint32(self.kx_version)
  }
}

///|
#deprecated("Use `==` instead")
pub extend IdPk with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend IdPk with Eq::{not_equal}

///|
pub extend IdPk with Debug::{to_repr}

///|
pub extend IdPk with Default::{default}

///|
pub extend IdPk with @lib.Sized::{size_of}

///|
pub extend IdPk with @lib.Read::{read, read_with_limit}

///|
pub extend IdPk with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct RegisterPeer {
  mut id : String
  mut serial : Int32
}

///|
pub impl @lib.Sized for RegisterPeer with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.id))
  }
  if self.serial != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.serial))
  }
  size
}

///|
pub impl Default for RegisterPeer with fn default() -> RegisterPeer {
  RegisterPeer::{ id: Default::default(), serial: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn RegisterPeer::RegisterPeer(id : String, serial : Int32) -> RegisterPeer {
  RegisterPeer::{ id, serial, }
}

///|
pub impl @lib.Read for RegisterPeer with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> RegisterPeer raise {
  let msg : RegisterPeer = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_string()
      (2, _) => msg.serial = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for RegisterPeer with fn write(
  self : RegisterPeer,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.id)
  }
  if self.serial != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.serial)
  }
}

///|
#deprecated("Use `==` instead")
pub extend RegisterPeer with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend RegisterPeer with Eq::{not_equal}

///|
pub extend RegisterPeer with Debug::{to_repr}

///|
pub extend RegisterPeer with Default::{default}

///|
pub extend RegisterPeer with @lib.Sized::{size_of}

///|
pub extend RegisterPeer with @lib.Read::{read, read_with_limit}

///|
pub extend RegisterPeer with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct RegisterPeerResponse {
  mut request_pk : Bool
}

///|
pub impl @lib.Sized for RegisterPeerResponse with fn size_of(self) {
  let mut size = 0U
  if self.request_pk != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.request_pk))
  }
  size
}

///|
pub impl Default for RegisterPeerResponse with fn default() -> RegisterPeerResponse {
  RegisterPeerResponse::{ request_pk: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn RegisterPeerResponse::RegisterPeerResponse(
  request_pk : Bool,
) -> RegisterPeerResponse {
  RegisterPeerResponse::{ request_pk, }
}

///|
pub impl @lib.Read for RegisterPeerResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> RegisterPeerResponse raise {
  let msg : RegisterPeerResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (2, _) => msg.request_pk = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for RegisterPeerResponse with fn write(
  self : RegisterPeerResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.request_pk != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.request_pk)
  }
}

///|
#deprecated("Use `==` instead")
pub extend RegisterPeerResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend RegisterPeerResponse with Eq::{not_equal}

///|
pub extend RegisterPeerResponse with Debug::{to_repr}

///|
pub extend RegisterPeerResponse with Default::{default}

///|
pub extend RegisterPeerResponse with @lib.Sized::{size_of}

///|
pub extend RegisterPeerResponse with @lib.Read::{read, read_with_limit}

///|
pub extend RegisterPeerResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PunchHoleRequest {
  mut id : String
  mut nat_type : NatType
  mut licence_key : String
  mut conn_type : ConnType
  mut token : String
  mut version : String
  mut udp_port : Int32
  mut force_relay : Bool
  mut upnp_port : Int32
  mut socket_addr_v6 : Bytes
  mut switch_code : String
  mut webrtc_sdp_offer : String
}

///|
pub impl @lib.Sized for PunchHoleRequest with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.id))
  }
  if self.nat_type != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.nat_type))
  }
  if self.licence_key != Default::default() {
    size += @lib.size_of_length_delimited_field(
      3U,
      @lib.size_of(self.licence_key),
    )
  }
  if self.conn_type != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.conn_type))
  }
  if self.token != Default::default() {
    size += @lib.size_of_length_delimited_field(5U, @lib.size_of(self.token))
  }
  if self.version != Default::default() {
    size += @lib.size_of_length_delimited_field(6U, @lib.size_of(self.version))
  }
  if self.udp_port != Default::default() {
    size += @lib.size_of_field(7U, @lib.size_of(self.udp_port))
  }
  if self.force_relay != Default::default() {
    size += @lib.size_of_field(8U, @lib.size_of(self.force_relay))
  }
  if self.upnp_port != Default::default() {
    size += @lib.size_of_field(9U, @lib.size_of(self.upnp_port))
  }
  if self.socket_addr_v6 != Default::default() {
    size += @lib.size_of_length_delimited_field(
      10U,
      @lib.size_of(self.socket_addr_v6),
    )
  }
  if self.switch_code != Default::default() {
    size += @lib.size_of_length_delimited_field(
      11U,
      @lib.size_of(self.switch_code),
    )
  }
  if self.webrtc_sdp_offer != Default::default() {
    size += @lib.size_of_length_delimited_field(
      12U,
      @lib.size_of(self.webrtc_sdp_offer),
    )
  }
  size
}

///|
pub impl Default for PunchHoleRequest with fn default() -> PunchHoleRequest {
  PunchHoleRequest::{
    id: Default::default(),
    nat_type: Default::default(),
    licence_key: Default::default(),
    conn_type: Default::default(),
    token: Default::default(),
    version: Default::default(),
    udp_port: Default::default(),
    force_relay: Default::default(),
    upnp_port: Default::default(),
    socket_addr_v6: Default::default(),
    switch_code: Default::default(),
    webrtc_sdp_offer: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn PunchHoleRequest::PunchHoleRequest(
  id : String,
  nat_type : NatType,
  licence_key : String,
  conn_type : ConnType,
  token : String,
  version : String,
  udp_port : Int32,
  force_relay : Bool,
  upnp_port : Int32,
  socket_addr_v6 : Bytes,
  switch_code : String,
  webrtc_sdp_offer : String,
) -> PunchHoleRequest {
  PunchHoleRequest::{
    id,
    nat_type,
    licence_key,
    conn_type,
    token,
    version,
    udp_port,
    force_relay,
    upnp_port,
    socket_addr_v6,
    switch_code,
    webrtc_sdp_offer,
  }
}

///|
pub impl @lib.Read for PunchHoleRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PunchHoleRequest raise {
  let msg : PunchHoleRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_string()
      (2, _) => msg.nat_type = reader |> @lib.read_enum() |> NatType::from_enum
      (3, _) => msg.licence_key = reader |> @lib.read_string()
      (4, _) =>
        msg.conn_type = reader |> @lib.read_enum() |> ConnType::from_enum
      (5, _) => msg.token = reader |> @lib.read_string()
      (6, _) => msg.version = reader |> @lib.read_string()
      (7, _) => msg.udp_port = reader |> @lib.read_int32()
      (8, _) => msg.force_relay = reader |> @lib.read_bool()
      (9, _) => msg.upnp_port = reader |> @lib.read_int32()
      (10, _) => msg.socket_addr_v6 = reader |> @lib.read_bytes()
      (11, _) => msg.switch_code = reader |> @lib.read_string()
      (12, _) => msg.webrtc_sdp_offer = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for PunchHoleRequest with fn write(
  self : PunchHoleRequest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.id)
  }
  if self.nat_type != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_enum(self.nat_type.to_enum())
  }
  if self.licence_key != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.licence_key)
  }
  if self.conn_type != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_enum(self.conn_type.to_enum())
  }
  if self.token != Default::default() {
    writer |> @lib.write_varint(42UL)
    writer |> @lib.write_string(self.token)
  }
  if self.version != Default::default() {
    writer |> @lib.write_varint(50UL)
    writer |> @lib.write_string(self.version)
  }
  if self.udp_port != Default::default() {
    writer |> @lib.write_varint(56UL)
    writer |> @lib.write_int32(self.udp_port)
  }
  if self.force_relay != Default::default() {
    writer |> @lib.write_varint(64UL)
    writer |> @lib.write_bool(self.force_relay)
  }
  if self.upnp_port != Default::default() {
    writer |> @lib.write_varint(72UL)
    writer |> @lib.write_int32(self.upnp_port)
  }
  if self.socket_addr_v6 != Default::default() {
    writer |> @lib.write_varint(82UL)
    writer |> @lib.write_bytes(self.socket_addr_v6)
  }
  if self.switch_code != Default::default() {
    writer |> @lib.write_varint(90UL)
    writer |> @lib.write_string(self.switch_code)
  }
  if self.webrtc_sdp_offer != Default::default() {
    writer |> @lib.write_varint(98UL)
    writer |> @lib.write_string(self.webrtc_sdp_offer)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PunchHoleRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PunchHoleRequest with Eq::{not_equal}

///|
pub extend PunchHoleRequest with Debug::{to_repr}

///|
pub extend PunchHoleRequest with Default::{default}

///|
pub extend PunchHoleRequest with @lib.Sized::{size_of}

///|
pub extend PunchHoleRequest with @lib.Read::{read, read_with_limit}

///|
pub extend PunchHoleRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) enum ControlPermissions_Permission {
  Keyboard
  RemotePrinter
  Clipboard
  File
  Audio
  Camera
  Terminal
  Tunnel
  Restart
  Recording
  BlockInput
  RemoteModify
  PrivacyMode
  Usb
  Unknown(@lib.Enum)
}

///|
pub fn ControlPermissions_Permission::to_enum(
  self : ControlPermissions_Permission,
) -> @lib.Enum {
  match self {
    ControlPermissions_Permission::Keyboard => 0
    ControlPermissions_Permission::RemotePrinter => 1
    ControlPermissions_Permission::Clipboard => 2
    ControlPermissions_Permission::File => 3
    ControlPermissions_Permission::Audio => 4
    ControlPermissions_Permission::Camera => 5
    ControlPermissions_Permission::Terminal => 6
    ControlPermissions_Permission::Tunnel => 7
    ControlPermissions_Permission::Restart => 8
    ControlPermissions_Permission::Recording => 9
    ControlPermissions_Permission::BlockInput => 10
    ControlPermissions_Permission::RemoteModify => 11
    ControlPermissions_Permission::PrivacyMode => 12
    ControlPermissions_Permission::Usb => 13
    ControlPermissions_Permission::Unknown(value) => value
  }
}

///|
pub fn ControlPermissions_Permission::from_enum(
  i : @lib.Enum,
) -> ControlPermissions_Permission {
  match i.0 {
    0 => ControlPermissions_Permission::Keyboard
    1 => ControlPermissions_Permission::RemotePrinter
    2 => ControlPermissions_Permission::Clipboard
    3 => ControlPermissions_Permission::File
    4 => ControlPermissions_Permission::Audio
    5 => ControlPermissions_Permission::Camera
    6 => ControlPermissions_Permission::Terminal
    7 => ControlPermissions_Permission::Tunnel
    8 => ControlPermissions_Permission::Restart
    9 => ControlPermissions_Permission::Recording
    10 => ControlPermissions_Permission::BlockInput
    11 => ControlPermissions_Permission::RemoteModify
    12 => ControlPermissions_Permission::PrivacyMode
    13 => ControlPermissions_Permission::Usb
    _ => ControlPermissions_Permission::Unknown(i)
  }
}

///|
pub impl Default for ControlPermissions_Permission with fn default() -> ControlPermissions_Permission {
  ControlPermissions_Permission::Keyboard
}

///|
pub impl @lib.Sized for ControlPermissions_Permission with fn size_of(
  self : ControlPermissions_Permission,
) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend ControlPermissions_Permission with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ControlPermissions_Permission with Eq::{not_equal}

///|
pub extend ControlPermissions_Permission with Debug::{to_repr}

///|
pub extend ControlPermissions_Permission with Default::{default}

///|
pub extend ControlPermissions_Permission with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) struct ControlPermissions {
  mut permissions : UInt64
}

///|
pub impl @lib.Sized for ControlPermissions with fn size_of(self) {
  let mut size = 0U
  if self.permissions != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.permissions))
  }
  size
}

///|
pub impl Default for ControlPermissions with fn default() -> ControlPermissions {
  ControlPermissions::{ permissions: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn ControlPermissions::ControlPermissions(
  permissions : UInt64,
) -> ControlPermissions {
  ControlPermissions::{ permissions, }
}

///|
pub impl @lib.Read for ControlPermissions with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> ControlPermissions raise {
  let msg : ControlPermissions = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.permissions = reader |> @lib.read_uint64()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for ControlPermissions with fn write(
  self : ControlPermissions,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.permissions != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_uint64(self.permissions)
  }
}

///|
#deprecated("Use `==` instead")
pub extend ControlPermissions with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ControlPermissions with Eq::{not_equal}

///|
pub extend ControlPermissions with Debug::{to_repr}

///|
pub extend ControlPermissions with Default::{default}

///|
pub extend ControlPermissions with @lib.Sized::{size_of}

///|
pub extend ControlPermissions with @lib.Read::{read, read_with_limit}

///|
pub extend ControlPermissions with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct ControlledContext {
  mut conn_audit_ref : String
}

///|
pub impl @lib.Sized for ControlledContext with fn size_of(self) {
  let mut size = 0U
  if self.conn_audit_ref != Default::default() {
    size += @lib.size_of_length_delimited_field(
      1U,
      @lib.size_of(self.conn_audit_ref),
    )
  }
  size
}

///|
pub impl Default for ControlledContext with fn default() -> ControlledContext {
  ControlledContext::{ conn_audit_ref: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn ControlledContext::ControlledContext(
  conn_audit_ref : String,
) -> ControlledContext {
  ControlledContext::{ conn_audit_ref, }
}

///|
pub impl @lib.Read for ControlledContext with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> ControlledContext raise {
  let msg : ControlledContext = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.conn_audit_ref = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for ControlledContext with fn write(
  self : ControlledContext,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.conn_audit_ref != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.conn_audit_ref)
  }
}

///|
#deprecated("Use `==` instead")
pub extend ControlledContext with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ControlledContext with Eq::{not_equal}

///|
pub extend ControlledContext with Debug::{to_repr}

///|
pub extend ControlledContext with Default::{default}

///|
pub extend ControlledContext with @lib.Sized::{size_of}

///|
pub extend ControlledContext with @lib.Read::{read, read_with_limit}

///|
pub extend ControlledContext with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PunchHole {
  mut socket_addr : Bytes
  mut relay_server : String
  mut nat_type : NatType
  mut udp_port : Int32
  mut force_relay : Bool
  mut upnp_port : Int32
  mut socket_addr_v6 : Bytes
  mut control_permissions : ControlPermissions?
  mut controlled_context : ControlledContext?
  mut webrtc_sdp_offer : String
}

///|
pub impl @lib.Sized for PunchHole with fn size_of(self) {
  let mut size = 0U
  if self.socket_addr != Default::default() {
    size += @lib.size_of_length_delimited_field(
      1U,
      @lib.size_of(self.socket_addr),
    )
  }
  if self.relay_server != Default::default() {
    size += @lib.size_of_length_delimited_field(
      2U,
      @lib.size_of(self.relay_server),
    )
  }
  if self.nat_type != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.nat_type))
  }
  if self.udp_port != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.udp_port))
  }
  if self.force_relay != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.force_relay))
  }
  if self.upnp_port != Default::default() {
    size += @lib.size_of_field(6U, @lib.size_of(self.upnp_port))
  }
  if self.socket_addr_v6 != Default::default() {
    size += @lib.size_of_length_delimited_field(
      7U,
      @lib.size_of(self.socket_addr_v6),
    )
  }
  if self.control_permissions is Some(v) {
    size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v))
  }
  if self.controlled_context is Some(v) {
    size += @lib.size_of_length_delimited_field(9U, @lib.size_of(v))
  }
  if self.webrtc_sdp_offer != Default::default() {
    size += @lib.size_of_length_delimited_field(
      10U,
      @lib.size_of(self.webrtc_sdp_offer),
    )
  }
  size
}

///|
pub impl Default for PunchHole with fn default() -> PunchHole {
  PunchHole::{
    socket_addr: Default::default(),
    relay_server: Default::default(),
    nat_type: Default::default(),
    udp_port: Default::default(),
    force_relay: Default::default(),
    upnp_port: Default::default(),
    socket_addr_v6: Default::default(),
    control_permissions: None,
    controlled_context: None,
    webrtc_sdp_offer: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn PunchHole::PunchHole(
  socket_addr : Bytes,
  relay_server : String,
  nat_type : NatType,
  udp_port : Int32,
  force_relay : Bool,
  upnp_port : Int32,
  socket_addr_v6 : Bytes,
  control_permissions? : ControlPermissions,
  controlled_context? : ControlledContext,
  webrtc_sdp_offer : String,
) -> PunchHole {
  PunchHole::{
    socket_addr,
    relay_server,
    nat_type,
    udp_port,
    force_relay,
    upnp_port,
    socket_addr_v6,
    control_permissions,
    controlled_context,
    webrtc_sdp_offer,
  }
}

///|
pub impl @lib.Read for PunchHole with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PunchHole raise {
  let msg : PunchHole = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.socket_addr = reader |> @lib.read_bytes()
      (2, _) => msg.relay_server = reader |> @lib.read_string()
      (3, _) => msg.nat_type = reader |> @lib.read_enum() |> NatType::from_enum
      (4, _) => msg.udp_port = reader |> @lib.read_int32()
      (5, _) => msg.force_relay = reader |> @lib.read_bool()
      (6, _) => msg.upnp_port = reader |> @lib.read_int32()
      (7, _) => msg.socket_addr_v6 = reader |> @lib.read_bytes()
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.control_permissions = (
            reader |> @lib.read_message() : ControlPermissions)
          |> Some
      (9, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.controlled_context = (
            reader |> @lib.read_message() : ControlledContext)
          |> Some
      (10, _) => msg.webrtc_sdp_offer = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for PunchHole with fn write(
  self : PunchHole,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.socket_addr != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(self.socket_addr)
  }
  if self.relay_server != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.relay_server)
  }
  if self.nat_type != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_enum(self.nat_type.to_enum())
  }
  if self.udp_port != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_int32(self.udp_port)
  }
  if self.force_relay != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_bool(self.force_relay)
  }
  if self.upnp_port != Default::default() {
    writer |> @lib.write_varint(48UL)
    writer |> @lib.write_int32(self.upnp_port)
  }
  if self.socket_addr_v6 != Default::default() {
    writer |> @lib.write_varint(58UL)
    writer |> @lib.write_bytes(self.socket_addr_v6)
  }
  if self.control_permissions is Some(v) {
    writer |> @lib.write_varint(66UL)
    writer |> @lib.write_message(v)
  }
  if self.controlled_context is Some(v) {
    writer |> @lib.write_varint(74UL)
    writer |> @lib.write_message(v)
  }
  if self.webrtc_sdp_offer != Default::default() {
    writer |> @lib.write_varint(82UL)
    writer |> @lib.write_string(self.webrtc_sdp_offer)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PunchHole with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PunchHole with Eq::{not_equal}

///|
pub extend PunchHole with Debug::{to_repr}

///|
pub extend PunchHole with Default::{default}

///|
pub extend PunchHole with @lib.Sized::{size_of}

///|
pub extend PunchHole with @lib.Read::{read, read_with_limit}

///|
pub extend PunchHole with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TestNatRequest {
  mut serial : Int32
}

///|
pub impl @lib.Sized for TestNatRequest with fn size_of(self) {
  let mut size = 0U
  if self.serial != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.serial))
  }
  size
}

///|
pub impl Default for TestNatRequest with fn default() -> TestNatRequest {
  TestNatRequest::{ serial: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn TestNatRequest::TestNatRequest(serial : Int32) -> TestNatRequest {
  TestNatRequest::{ serial, }
}

///|
pub impl @lib.Read for TestNatRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TestNatRequest raise {
  let msg : TestNatRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.serial = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for TestNatRequest with fn write(
  self : TestNatRequest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.serial != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.serial)
  }
}

///|
#deprecated("Use `==` instead")
pub extend TestNatRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TestNatRequest with Eq::{not_equal}

///|
pub extend TestNatRequest with Debug::{to_repr}

///|
pub extend TestNatRequest with Default::{default}

///|
pub extend TestNatRequest with @lib.Sized::{size_of}

///|
pub extend TestNatRequest with @lib.Read::{read, read_with_limit}

///|
pub extend TestNatRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TestNatResponse {
  mut port : Int32
  mut cu : ConfigUpdate?
}

///|
pub impl @lib.Sized for TestNatResponse with fn size_of(self) {
  let mut size = 0U
  if self.port != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.port))
  }
  if self.cu is Some(v) {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v))
  }
  size
}

///|
pub impl Default for TestNatResponse with fn default() -> TestNatResponse {
  TestNatResponse::{ port: Default::default(), cu: None, }
}

///|
#alias(new, deprecated)
pub fn TestNatResponse::TestNatResponse(
  port : Int32,
  cu? : ConfigUpdate,
) -> TestNatResponse {
  TestNatResponse::{ port, cu, }
}

///|
pub impl @lib.Read for TestNatResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TestNatResponse raise {
  let msg : TestNatResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.port = reader |> @lib.read_int32()
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.cu = (reader |> @lib.read_message() : ConfigUpdate) |> Some
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for TestNatResponse with fn write(
  self : TestNatResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.port != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.port)
  }
  if self.cu is Some(v) {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_message(v)
  }
}

///|
#deprecated("Use `==` instead")
pub extend TestNatResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TestNatResponse with Eq::{not_equal}

///|
pub extend TestNatResponse with Debug::{to_repr}

///|
pub extend TestNatResponse with Default::{default}

///|
pub extend TestNatResponse with @lib.Sized::{size_of}

///|
pub extend TestNatResponse with @lib.Read::{read, read_with_limit}

///|
pub extend TestNatResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PunchHoleSent {
  mut socket_addr : Bytes
  mut id : String
  mut relay_server : String
  mut nat_type : NatType
  mut version : String
  mut upnp_port : Int32
  mut socket_addr_v6 : Bytes
  mut webrtc_sdp_answer : String
}

///|
pub impl @lib.Sized for PunchHoleSent with fn size_of(self) {
  let mut size = 0U
  if self.socket_addr != Default::default() {
    size += @lib.size_of_length_delimited_field(
      1U,
      @lib.size_of(self.socket_addr),
    )
  }
  if self.id != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.id))
  }
  if self.relay_server != Default::default() {
    size += @lib.size_of_length_delimited_field(
      3U,
      @lib.size_of(self.relay_server),
    )
  }
  if self.nat_type != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.nat_type))
  }
  if self.version != Default::default() {
    size += @lib.size_of_length_delimited_field(5U, @lib.size_of(self.version))
  }
  if self.upnp_port != Default::default() {
    size += @lib.size_of_field(6U, @lib.size_of(self.upnp_port))
  }
  if self.socket_addr_v6 != Default::default() {
    size += @lib.size_of_length_delimited_field(
      7U,
      @lib.size_of(self.socket_addr_v6),
    )
  }
  if self.webrtc_sdp_answer != Default::default() {
    size += @lib.size_of_length_delimited_field(
      8U,
      @lib.size_of(self.webrtc_sdp_answer),
    )
  }
  size
}

///|
pub impl Default for PunchHoleSent with fn default() -> PunchHoleSent {
  PunchHoleSent::{
    socket_addr: Default::default(),
    id: Default::default(),
    relay_server: Default::default(),
    nat_type: Default::default(),
    version: Default::default(),
    upnp_port: Default::default(),
    socket_addr_v6: Default::default(),
    webrtc_sdp_answer: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn PunchHoleSent::PunchHoleSent(
  socket_addr : Bytes,
  id : String,
  relay_server : String,
  nat_type : NatType,
  version : String,
  upnp_port : Int32,
  socket_addr_v6 : Bytes,
  webrtc_sdp_answer : String,
) -> PunchHoleSent {
  PunchHoleSent::{
    socket_addr,
    id,
    relay_server,
    nat_type,
    version,
    upnp_port,
    socket_addr_v6,
    webrtc_sdp_answer,
  }
}

///|
pub impl @lib.Read for PunchHoleSent with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PunchHoleSent raise {
  let msg : PunchHoleSent = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.socket_addr = reader |> @lib.read_bytes()
      (2, _) => msg.id = reader |> @lib.read_string()
      (3, _) => msg.relay_server = reader |> @lib.read_string()
      (4, _) => msg.nat_type = reader |> @lib.read_enum() |> NatType::from_enum
      (5, _) => msg.version = reader |> @lib.read_string()
      (6, _) => msg.upnp_port = reader |> @lib.read_int32()
      (7, _) => msg.socket_addr_v6 = reader |> @lib.read_bytes()
      (8, _) => msg.webrtc_sdp_answer = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for PunchHoleSent with fn write(
  self : PunchHoleSent,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.socket_addr != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(self.socket_addr)
  }
  if self.id != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.id)
  }
  if self.relay_server != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.relay_server)
  }
  if self.nat_type != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_enum(self.nat_type.to_enum())
  }
  if self.version != Default::default() {
    writer |> @lib.write_varint(42UL)
    writer |> @lib.write_string(self.version)
  }
  if self.upnp_port != Default::default() {
    writer |> @lib.write_varint(48UL)
    writer |> @lib.write_int32(self.upnp_port)
  }
  if self.socket_addr_v6 != Default::default() {
    writer |> @lib.write_varint(58UL)
    writer |> @lib.write_bytes(self.socket_addr_v6)
  }
  if self.webrtc_sdp_answer != Default::default() {
    writer |> @lib.write_varint(66UL)
    writer |> @lib.write_string(self.webrtc_sdp_answer)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PunchHoleSent with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PunchHoleSent with Eq::{not_equal}

///|
pub extend PunchHoleSent with Debug::{to_repr}

///|
pub extend PunchHoleSent with Default::{default}

///|
pub extend PunchHoleSent with @lib.Sized::{size_of}

///|
pub extend PunchHoleSent with @lib.Read::{read, read_with_limit}

///|
pub extend PunchHoleSent with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct RegisterPk {
  mut id : String
  mut uuid : Bytes
  mut pk : Bytes
  mut old_id : String
  mut no_register_device : Bool
}

///|
pub impl @lib.Sized for RegisterPk with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.id))
  }
  if self.uuid != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.uuid))
  }
  if self.pk != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.pk))
  }
  if self.old_id != Default::default() {
    size += @lib.size_of_length_delimited_field(4U, @lib.size_of(self.old_id))
  }
  if self.no_register_device != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.no_register_device))
  }
  size
}

///|
pub impl Default for RegisterPk with fn default() -> RegisterPk {
  RegisterPk::{
    id: Default::default(),
    uuid: Default::default(),
    pk: Default::default(),
    old_id: Default::default(),
    no_register_device: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn RegisterPk::RegisterPk(
  id : String,
  uuid : Bytes,
  pk : Bytes,
  old_id : String,
  no_register_device : Bool,
) -> RegisterPk {
  RegisterPk::{ id, uuid, pk, old_id, no_register_device, }
}

///|
pub impl @lib.Read for RegisterPk with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> RegisterPk raise {
  let msg : RegisterPk = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_string()
      (2, _) => msg.uuid = reader |> @lib.read_bytes()
      (3, _) => msg.pk = reader |> @lib.read_bytes()
      (4, _) => msg.old_id = reader |> @lib.read_string()
      (5, _) => msg.no_register_device = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for RegisterPk with fn write(
  self : RegisterPk,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.id)
  }
  if self.uuid != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_bytes(self.uuid)
  }
  if self.pk != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_bytes(self.pk)
  }
  if self.old_id != Default::default() {
    writer |> @lib.write_varint(34UL)
    writer |> @lib.write_string(self.old_id)
  }
  if self.no_register_device != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_bool(self.no_register_device)
  }
}

///|
#deprecated("Use `==` instead")
pub extend RegisterPk with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend RegisterPk with Eq::{not_equal}

///|
pub extend RegisterPk with Debug::{to_repr}

///|
pub extend RegisterPk with Default::{default}

///|
pub extend RegisterPk with @lib.Sized::{size_of}

///|
pub extend RegisterPk with @lib.Read::{read, read_with_limit}

///|
pub extend RegisterPk with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) enum RegisterPkResponse_Result {
  OK
  UUID_MISMATCH
  ID_EXISTS
  TOO_FREQUENT
  INVALID_ID_FORMAT
  NOT_SUPPORT
  SERVER_ERROR
  NOT_DEPLOYED
  Unknown(@lib.Enum)
}

///|
pub fn RegisterPkResponse_Result::to_enum(
  self : RegisterPkResponse_Result,
) -> @lib.Enum {
  match self {
    RegisterPkResponse_Result::OK => 0
    RegisterPkResponse_Result::UUID_MISMATCH => 2
    RegisterPkResponse_Result::ID_EXISTS => 3
    RegisterPkResponse_Result::TOO_FREQUENT => 4
    RegisterPkResponse_Result::INVALID_ID_FORMAT => 5
    RegisterPkResponse_Result::NOT_SUPPORT => 6
    RegisterPkResponse_Result::SERVER_ERROR => 7
    RegisterPkResponse_Result::NOT_DEPLOYED => 8
    RegisterPkResponse_Result::Unknown(value) => value
  }
}

///|
pub fn RegisterPkResponse_Result::from_enum(
  i : @lib.Enum,
) -> RegisterPkResponse_Result {
  match i.0 {
    0 => RegisterPkResponse_Result::OK
    2 => RegisterPkResponse_Result::UUID_MISMATCH
    3 => RegisterPkResponse_Result::ID_EXISTS
    4 => RegisterPkResponse_Result::TOO_FREQUENT
    5 => RegisterPkResponse_Result::INVALID_ID_FORMAT
    6 => RegisterPkResponse_Result::NOT_SUPPORT
    7 => RegisterPkResponse_Result::SERVER_ERROR
    8 => RegisterPkResponse_Result::NOT_DEPLOYED
    _ => RegisterPkResponse_Result::Unknown(i)
  }
}

///|
pub impl Default for RegisterPkResponse_Result with fn default() -> RegisterPkResponse_Result {
  RegisterPkResponse_Result::OK
}

///|
pub impl @lib.Sized for RegisterPkResponse_Result with fn size_of(
  self : RegisterPkResponse_Result,
) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend RegisterPkResponse_Result with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend RegisterPkResponse_Result with Eq::{not_equal}

///|
pub extend RegisterPkResponse_Result with Debug::{to_repr}

///|
pub extend RegisterPkResponse_Result with Default::{default}

///|
pub extend RegisterPkResponse_Result with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) struct RegisterPkResponse {
  mut result : RegisterPkResponse_Result
  mut keep_alive : Int32
}

///|
pub impl @lib.Sized for RegisterPkResponse with fn size_of(self) {
  let mut size = 0U
  if self.result != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.result))
  }
  if self.keep_alive != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.keep_alive))
  }
  size
}

///|
pub impl Default for RegisterPkResponse with fn default() -> RegisterPkResponse {
  RegisterPkResponse::{
    result: Default::default(),
    keep_alive: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn RegisterPkResponse::RegisterPkResponse(
  result : RegisterPkResponse_Result,
  keep_alive : Int32,
) -> RegisterPkResponse {
  RegisterPkResponse::{ result, keep_alive, }
}

///|
pub impl @lib.Read for RegisterPkResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> RegisterPkResponse raise {
  let msg : RegisterPkResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) =>
        msg.result = reader
          |> @lib.read_enum()
          |> RegisterPkResponse_Result::from_enum
      (2, _) => msg.keep_alive = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for RegisterPkResponse with fn write(
  self : RegisterPkResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.result != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_enum(self.result.to_enum())
  }
  if self.keep_alive != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.keep_alive)
  }
}

///|
#deprecated("Use `==` instead")
pub extend RegisterPkResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend RegisterPkResponse with Eq::{not_equal}

///|
pub extend RegisterPkResponse with Debug::{to_repr}

///|
pub extend RegisterPkResponse with Default::{default}

///|
pub extend RegisterPkResponse with @lib.Sized::{size_of}

///|
pub extend RegisterPkResponse with @lib.Read::{read, read_with_limit}

///|
pub extend RegisterPkResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) enum PunchHoleResponse_Failure {
  ID_NOT_EXIST
  OFFLINE
  LICENSE_MISMATCH
  LICENSE_OVERUSE
  Unknown(@lib.Enum)
}

///|
pub fn PunchHoleResponse_Failure::to_enum(
  self : PunchHoleResponse_Failure,
) -> @lib.Enum {
  match self {
    PunchHoleResponse_Failure::ID_NOT_EXIST => 0
    PunchHoleResponse_Failure::OFFLINE => 2
    PunchHoleResponse_Failure::LICENSE_MISMATCH => 3
    PunchHoleResponse_Failure::LICENSE_OVERUSE => 4
    PunchHoleResponse_Failure::Unknown(value) => value
  }
}

///|
pub fn PunchHoleResponse_Failure::from_enum(
  i : @lib.Enum,
) -> PunchHoleResponse_Failure {
  match i.0 {
    0 => PunchHoleResponse_Failure::ID_NOT_EXIST
    2 => PunchHoleResponse_Failure::OFFLINE
    3 => PunchHoleResponse_Failure::LICENSE_MISMATCH
    4 => PunchHoleResponse_Failure::LICENSE_OVERUSE
    _ => PunchHoleResponse_Failure::Unknown(i)
  }
}

///|
pub impl Default for PunchHoleResponse_Failure with fn default() -> PunchHoleResponse_Failure {
  PunchHoleResponse_Failure::ID_NOT_EXIST
}

///|
pub impl @lib.Sized for PunchHoleResponse_Failure with fn size_of(
  self : PunchHoleResponse_Failure,
) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend PunchHoleResponse_Failure with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PunchHoleResponse_Failure with Eq::{not_equal}

///|
pub extend PunchHoleResponse_Failure with Debug::{to_repr}

///|
pub extend PunchHoleResponse_Failure with Default::{default}

///|
pub extend PunchHoleResponse_Failure with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) struct PunchHoleResponse {
  mut socket_addr : Bytes
  mut pk : Bytes
  mut failure : PunchHoleResponse_Failure
  mut relay_server : String
  mut other_failure : String
  mut feedback : Int32
  mut is_udp : Bool
  mut upnp_port : Int32
  mut socket_addr_v6 : Bytes
  mut webrtc_sdp_answer : String
  mut union : PunchHoleResponse_Union
}

///|
#derive(Eq, Debug)
pub(all) enum PunchHoleResponse_Union {
  NatType(NatType)
  IsLocal(Bool)
  NotSet
}

///|
pub impl Default for PunchHoleResponse_Union with fn default() -> PunchHoleResponse_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend PunchHoleResponse_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PunchHoleResponse_Union with Eq::{not_equal}

///|
pub extend PunchHoleResponse_Union with Debug::{to_repr}

///|
pub extend PunchHoleResponse_Union with Default::{default}

///|
pub impl @lib.Sized for PunchHoleResponse with fn size_of(self) {
  let mut size = 0U
  if self.socket_addr != Default::default() {
    size += @lib.size_of_length_delimited_field(
      1U,
      @lib.size_of(self.socket_addr),
    )
  }
  if self.pk != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.pk))
  }
  if self.failure != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.failure))
  }
  if self.relay_server != Default::default() {
    size += @lib.size_of_length_delimited_field(
      4U,
      @lib.size_of(self.relay_server),
    )
  }
  if self.other_failure != Default::default() {
    size += @lib.size_of_length_delimited_field(
      7U,
      @lib.size_of(self.other_failure),
    )
  }
  if self.feedback != Default::default() {
    size += @lib.size_of_field(8U, @lib.size_of(self.feedback))
  }
  if self.is_udp != Default::default() {
    size += @lib.size_of_field(9U, @lib.size_of(self.is_udp))
  }
  if self.upnp_port != Default::default() {
    size += @lib.size_of_field(10U, @lib.size_of(self.upnp_port))
  }
  if self.socket_addr_v6 != Default::default() {
    size += @lib.size_of_length_delimited_field(
      11U,
      @lib.size_of(self.socket_addr_v6),
    )
  }
  if self.webrtc_sdp_answer != Default::default() {
    size += @lib.size_of_length_delimited_field(
      12U,
      @lib.size_of(self.webrtc_sdp_answer),
    )
  }
  match self.union {
    NatType(v) => size += @lib.size_of_field(5U, @lib.size_of(v))
    IsLocal(v) => size += @lib.size_of_field(6U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for PunchHoleResponse with fn default() -> PunchHoleResponse {
  PunchHoleResponse::{
    socket_addr: Default::default(),
    pk: Default::default(),
    failure: Default::default(),
    relay_server: Default::default(),
    other_failure: Default::default(),
    feedback: Default::default(),
    is_udp: Default::default(),
    upnp_port: Default::default(),
    socket_addr_v6: Default::default(),
    webrtc_sdp_answer: Default::default(),
    union: PunchHoleResponse_Union::NotSet,
  }
}

///|
#alias(new, deprecated)
pub fn PunchHoleResponse::PunchHoleResponse(
  socket_addr : Bytes,
  pk : Bytes,
  failure : PunchHoleResponse_Failure,
  relay_server : String,
  other_failure : String,
  feedback : Int32,
  is_udp : Bool,
  upnp_port : Int32,
  socket_addr_v6 : Bytes,
  webrtc_sdp_answer : String,
  union~ : PunchHoleResponse_Union = PunchHoleResponse_Union::NotSet,
) -> PunchHoleResponse {
  PunchHoleResponse::{
    socket_addr,
    pk,
    failure,
    relay_server,
    other_failure,
    feedback,
    is_udp,
    upnp_port,
    socket_addr_v6,
    webrtc_sdp_answer,
    union,
  }
}

///|
pub impl @lib.Read for PunchHoleResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PunchHoleResponse raise {
  let msg : PunchHoleResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.socket_addr = reader |> @lib.read_bytes()
      (2, _) => msg.pk = reader |> @lib.read_bytes()
      (3, _) =>
        msg.failure = reader
          |> @lib.read_enum()
          |> PunchHoleResponse_Failure::from_enum
      (4, _) => msg.relay_server = reader |> @lib.read_string()
      (7, _) => msg.other_failure = reader |> @lib.read_string()
      (8, _) => msg.feedback = reader |> @lib.read_int32()
      (9, _) => msg.is_udp = reader |> @lib.read_bool()
      (10, _) => msg.upnp_port = reader |> @lib.read_int32()
      (11, _) => msg.socket_addr_v6 = reader |> @lib.read_bytes()
      (12, _) => msg.webrtc_sdp_answer = reader |> @lib.read_string()
      (5, _) =>
        msg.union = reader
          |> @lib.read_enum()
          |> NatType::from_enum
          |> PunchHoleResponse_Union::NatType
      (6, _) =>
        msg.union = reader
          |> @lib.read_bool()
          |> PunchHoleResponse_Union::IsLocal
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for PunchHoleResponse with fn write(
  self : PunchHoleResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.socket_addr != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(self.socket_addr)
  }
  if self.pk != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_bytes(self.pk)
  }
  if self.failure != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_enum(self.failure.to_enum())
  }
  if self.relay_server != Default::default() {
    writer |> @lib.write_varint(34UL)
    writer |> @lib.write_string(self.relay_server)
  }
  if self.other_failure != Default::default() {
    writer |> @lib.write_varint(58UL)
    writer |> @lib.write_string(self.other_failure)
  }
  if self.feedback != Default::default() {
    writer |> @lib.write_varint(64UL)
    writer |> @lib.write_int32(self.feedback)
  }
  if self.is_udp != Default::default() {
    writer |> @lib.write_varint(72UL)
    writer |> @lib.write_bool(self.is_udp)
  }
  if self.upnp_port != Default::default() {
    writer |> @lib.write_varint(80UL)
    writer |> @lib.write_int32(self.upnp_port)
  }
  if self.socket_addr_v6 != Default::default() {
    writer |> @lib.write_varint(90UL)
    writer |> @lib.write_bytes(self.socket_addr_v6)
  }
  if self.webrtc_sdp_answer != Default::default() {
    writer |> @lib.write_varint(98UL)
    writer |> @lib.write_string(self.webrtc_sdp_answer)
  }
  match self.union {
    PunchHoleResponse_Union::NatType(v) => {
      writer |> @lib.write_varint(40UL)
      writer |> @lib.write_enum(v.to_enum())
    }
    PunchHoleResponse_Union::IsLocal(v) => {
      writer |> @lib.write_varint(48UL)
      writer |> @lib.write_bool(v)
    }
    PunchHoleResponse_Union::NotSet => ()
  }
}

///|
#deprecated("Use `==` instead")
pub extend PunchHoleResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PunchHoleResponse with Eq::{not_equal}

///|
pub extend PunchHoleResponse with Debug::{to_repr}

///|
pub extend PunchHoleResponse with Default::{default}

///|
pub extend PunchHoleResponse with @lib.Sized::{size_of}

///|
pub extend PunchHoleResponse with @lib.Read::{read, read_with_limit}

///|
pub extend PunchHoleResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct ConfigUpdate {
  mut serial : Int32
  mut rendezvous_servers : Array[String]
}

///|
pub impl @lib.Sized for ConfigUpdate with fn size_of(self) {
  let mut size = 0U
  if self.serial != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.serial))
  }
  for s in self.rendezvous_servers {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(s))
  }
  size
}

///|
pub impl Default for ConfigUpdate with fn default() -> ConfigUpdate {
  ConfigUpdate::{ serial: Default::default(), rendezvous_servers: [], }
}

///|
#alias(new, deprecated)
pub fn ConfigUpdate::ConfigUpdate(
  serial : Int32,
  rendezvous_servers : Array[String],
) -> ConfigUpdate {
  ConfigUpdate::{ serial, rendezvous_servers, }
}

///|
pub impl @lib.Read for ConfigUpdate with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> ConfigUpdate raise {
  let msg : ConfigUpdate = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.serial = reader |> @lib.read_int32()
      (2, _) => msg.rendezvous_servers.push(reader |> @lib.read_string())
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for ConfigUpdate with fn write(
  self : ConfigUpdate,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.serial != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.serial)
  }
  for item in self.rendezvous_servers {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(item)
  }
}

///|
#deprecated("Use `==` instead")
pub extend ConfigUpdate with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ConfigUpdate with Eq::{not_equal}

///|
pub extend ConfigUpdate with Debug::{to_repr}

///|
pub extend ConfigUpdate with Default::{default}

///|
pub extend ConfigUpdate with @lib.Sized::{size_of}

///|
pub extend ConfigUpdate with @lib.Read::{read, read_with_limit}

///|
pub extend ConfigUpdate with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct RequestRelay {
  mut id : String
  mut uuid : String
  mut socket_addr : Bytes
  mut relay_server : String
  mut secure : Bool
  mut licence_key : String
  mut conn_type : ConnType
  mut token : String
  mut control_permissions : ControlPermissions?
  mut controlled_context : ControlledContext?
  mut switch_code : String
}

///|
pub impl @lib.Sized for RequestRelay with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.id))
  }
  if self.uuid != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.uuid))
  }
  if self.socket_addr != Default::default() {
    size += @lib.size_of_length_delimited_field(
      3U,
      @lib.size_of(self.socket_addr),
    )
  }
  if self.relay_server != Default::default() {
    size += @lib.size_of_length_delimited_field(
      4U,
      @lib.size_of(self.relay_server),
    )
  }
  if self.secure != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.secure))
  }
  if self.licence_key != Default::default() {
    size += @lib.size_of_length_delimited_field(
      6U,
      @lib.size_of(self.licence_key),
    )
  }
  if self.conn_type != Default::default() {
    size += @lib.size_of_field(7U, @lib.size_of(self.conn_type))
  }
  if self.token != Default::default() {
    size += @lib.size_of_length_delimited_field(8U, @lib.size_of(self.token))
  }
  if self.control_permissions is Some(v) {
    size += @lib.size_of_length_delimited_field(9U, @lib.size_of(v))
  }
  if self.controlled_context is Some(v) {
    size += @lib.size_of_length_delimited_field(10U, @lib.size_of(v))
  }
  if self.switch_code != Default::default() {
    size += @lib.size_of_length_delimited_field(
      11U,
      @lib.size_of(self.switch_code),
    )
  }
  size
}

///|
pub impl Default for RequestRelay with fn default() -> RequestRelay {
  RequestRelay::{
    id: Default::default(),
    uuid: Default::default(),
    socket_addr: Default::default(),
    relay_server: Default::default(),
    secure: Default::default(),
    licence_key: Default::default(),
    conn_type: Default::default(),
    token: Default::default(),
    control_permissions: None,
    controlled_context: None,
    switch_code: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn RequestRelay::RequestRelay(
  id : String,
  uuid : String,
  socket_addr : Bytes,
  relay_server : String,
  secure : Bool,
  licence_key : String,
  conn_type : ConnType,
  token : String,
  control_permissions? : ControlPermissions,
  controlled_context? : ControlledContext,
  switch_code : String,
) -> RequestRelay {
  RequestRelay::{
    id,
    uuid,
    socket_addr,
    relay_server,
    secure,
    licence_key,
    conn_type,
    token,
    control_permissions,
    controlled_context,
    switch_code,
  }
}

///|
pub impl @lib.Read for RequestRelay with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> RequestRelay raise {
  let msg : RequestRelay = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_string()
      (2, _) => msg.uuid = reader |> @lib.read_string()
      (3, _) => msg.socket_addr = reader |> @lib.read_bytes()
      (4, _) => msg.relay_server = reader |> @lib.read_string()
      (5, _) => msg.secure = reader |> @lib.read_bool()
      (6, _) => msg.licence_key = reader |> @lib.read_string()
      (7, _) =>
        msg.conn_type = reader |> @lib.read_enum() |> ConnType::from_enum
      (8, _) => msg.token = reader |> @lib.read_string()
      (9, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.control_permissions = (
            reader |> @lib.read_message() : ControlPermissions)
          |> Some
      (10, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.controlled_context = (
            reader |> @lib.read_message() : ControlledContext)
          |> Some
      (11, _) => msg.switch_code = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for RequestRelay with fn write(
  self : RequestRelay,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.id)
  }
  if self.uuid != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.uuid)
  }
  if self.socket_addr != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_bytes(self.socket_addr)
  }
  if self.relay_server != Default::default() {
    writer |> @lib.write_varint(34UL)
    writer |> @lib.write_string(self.relay_server)
  }
  if self.secure != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_bool(self.secure)
  }
  if self.licence_key != Default::default() {
    writer |> @lib.write_varint(50UL)
    writer |> @lib.write_string(self.licence_key)
  }
  if self.conn_type != Default::default() {
    writer |> @lib.write_varint(56UL)
    writer |> @lib.write_enum(self.conn_type.to_enum())
  }
  if self.token != Default::default() {
    writer |> @lib.write_varint(66UL)
    writer |> @lib.write_string(self.token)
  }
  if self.control_permissions is Some(v) {
    writer |> @lib.write_varint(74UL)
    writer |> @lib.write_message(v)
  }
  if self.controlled_context is Some(v) {
    writer |> @lib.write_varint(82UL)
    writer |> @lib.write_message(v)
  }
  if self.switch_code != Default::default() {
    writer |> @lib.write_varint(90UL)
    writer |> @lib.write_string(self.switch_code)
  }
}

///|
#deprecated("Use `==` instead")
pub extend RequestRelay with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend RequestRelay with Eq::{not_equal}

///|
pub extend RequestRelay with Debug::{to_repr}

///|
pub extend RequestRelay with Default::{default}

///|
pub extend RequestRelay with @lib.Sized::{size_of}

///|
pub extend RequestRelay with @lib.Read::{read, read_with_limit}

///|
pub extend RequestRelay with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct RelayResponse {
  mut socket_addr : Bytes
  mut uuid : String
  mut relay_server : String
  mut refuse_reason : String
  mut version : String
  mut feedback : Int32
  mut socket_addr_v6 : Bytes
  mut upnp_port : Int32
  mut webrtc_sdp_answer : String
  mut union : RelayResponse_Union
}

///|
#derive(Eq, Debug)
pub(all) enum RelayResponse_Union {
  Id(String)
  Pk(Bytes)
  NotSet
}

///|
pub impl Default for RelayResponse_Union with fn default() -> RelayResponse_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend RelayResponse_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend RelayResponse_Union with Eq::{not_equal}

///|
pub extend RelayResponse_Union with Debug::{to_repr}

///|
pub extend RelayResponse_Union with Default::{default}

///|
pub impl @lib.Sized for RelayResponse with fn size_of(self) {
  let mut size = 0U
  if self.socket_addr != Default::default() {
    size += @lib.size_of_length_delimited_field(
      1U,
      @lib.size_of(self.socket_addr),
    )
  }
  if self.uuid != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.uuid))
  }
  if self.relay_server != Default::default() {
    size += @lib.size_of_length_delimited_field(
      3U,
      @lib.size_of(self.relay_server),
    )
  }
  if self.refuse_reason != Default::default() {
    size += @lib.size_of_length_delimited_field(
      6U,
      @lib.size_of(self.refuse_reason),
    )
  }
  if self.version != Default::default() {
    size += @lib.size_of_length_delimited_field(7U, @lib.size_of(self.version))
  }
  if self.feedback != Default::default() {
    size += @lib.size_of_field(9U, @lib.size_of(self.feedback))
  }
  if self.socket_addr_v6 != Default::default() {
    size += @lib.size_of_length_delimited_field(
      10U,
      @lib.size_of(self.socket_addr_v6),
    )
  }
  if self.upnp_port != Default::default() {
    size += @lib.size_of_field(11U, @lib.size_of(self.upnp_port))
  }
  if self.webrtc_sdp_answer != Default::default() {
    size += @lib.size_of_length_delimited_field(
      12U,
      @lib.size_of(self.webrtc_sdp_answer),
    )
  }
  match self.union {
    Id(v) => size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v))
    Pk(v) => size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for RelayResponse with fn default() -> RelayResponse {
  RelayResponse::{
    socket_addr: Default::default(),
    uuid: Default::default(),
    relay_server: Default::default(),
    refuse_reason: Default::default(),
    version: Default::default(),
    feedback: Default::default(),
    socket_addr_v6: Default::default(),
    upnp_port: Default::default(),
    webrtc_sdp_answer: Default::default(),
    union: RelayResponse_Union::NotSet,
  }
}

///|
#alias(new, deprecated)
pub fn RelayResponse::RelayResponse(
  socket_addr : Bytes,
  uuid : String,
  relay_server : String,
  refuse_reason : String,
  version : String,
  feedback : Int32,
  socket_addr_v6 : Bytes,
  upnp_port : Int32,
  webrtc_sdp_answer : String,
  union~ : RelayResponse_Union = RelayResponse_Union::NotSet,
) -> RelayResponse {
  RelayResponse::{
    socket_addr,
    uuid,
    relay_server,
    refuse_reason,
    version,
    feedback,
    socket_addr_v6,
    upnp_port,
    webrtc_sdp_answer,
    union,
  }
}

///|
pub impl @lib.Read for RelayResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> RelayResponse raise {
  let msg : RelayResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.socket_addr = reader |> @lib.read_bytes()
      (2, _) => msg.uuid = reader |> @lib.read_string()
      (3, _) => msg.relay_server = reader |> @lib.read_string()
      (6, _) => msg.refuse_reason = reader |> @lib.read_string()
      (7, _) => msg.version = reader |> @lib.read_string()
      (9, _) => msg.feedback = reader |> @lib.read_int32()
      (10, _) => msg.socket_addr_v6 = reader |> @lib.read_bytes()
      (11, _) => msg.upnp_port = reader |> @lib.read_int32()
      (12, _) => msg.webrtc_sdp_answer = reader |> @lib.read_string()
      (4, _) =>
        msg.union = reader |> @lib.read_string() |> RelayResponse_Union::Id
      (5, _) =>
        msg.union = reader |> @lib.read_bytes() |> RelayResponse_Union::Pk
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for RelayResponse with fn write(
  self : RelayResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.socket_addr != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(self.socket_addr)
  }
  if self.uuid != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.uuid)
  }
  if self.relay_server != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.relay_server)
  }
  if self.refuse_reason != Default::default() {
    writer |> @lib.write_varint(50UL)
    writer |> @lib.write_string(self.refuse_reason)
  }
  if self.version != Default::default() {
    writer |> @lib.write_varint(58UL)
    writer |> @lib.write_string(self.version)
  }
  if self.feedback != Default::default() {
    writer |> @lib.write_varint(72UL)
    writer |> @lib.write_int32(self.feedback)
  }
  if self.socket_addr_v6 != Default::default() {
    writer |> @lib.write_varint(82UL)
    writer |> @lib.write_bytes(self.socket_addr_v6)
  }
  if self.upnp_port != Default::default() {
    writer |> @lib.write_varint(88UL)
    writer |> @lib.write_int32(self.upnp_port)
  }
  if self.webrtc_sdp_answer != Default::default() {
    writer |> @lib.write_varint(98UL)
    writer |> @lib.write_string(self.webrtc_sdp_answer)
  }
  match self.union {
    RelayResponse_Union::Id(v) => {
      writer |> @lib.write_varint(34UL)
      writer |> @lib.write_string(v)
    }
    RelayResponse_Union::Pk(v) => {
      writer |> @lib.write_varint(42UL)
      writer |> @lib.write_bytes(v)
    }
    RelayResponse_Union::NotSet => ()
  }
}

///|
#deprecated("Use `==` instead")
pub extend RelayResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend RelayResponse with Eq::{not_equal}

///|
pub extend RelayResponse with Debug::{to_repr}

///|
pub extend RelayResponse with Default::{default}

///|
pub extend RelayResponse with @lib.Sized::{size_of}

///|
pub extend RelayResponse with @lib.Read::{read, read_with_limit}

///|
pub extend RelayResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct SoftwareUpdate {
  mut url : String
}

///|
pub impl @lib.Sized for SoftwareUpdate with fn size_of(self) {
  let mut size = 0U
  if self.url != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.url))
  }
  size
}

///|
pub impl Default for SoftwareUpdate with fn default() -> SoftwareUpdate {
  SoftwareUpdate::{ url: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn SoftwareUpdate::SoftwareUpdate(url : String) -> SoftwareUpdate {
  SoftwareUpdate::{ url, }
}

///|
pub impl @lib.Read for SoftwareUpdate with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> SoftwareUpdate raise {
  let msg : SoftwareUpdate = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.url = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for SoftwareUpdate with fn write(
  self : SoftwareUpdate,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.url != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.url)
  }
}

///|
#deprecated("Use `==` instead")
pub extend SoftwareUpdate with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend SoftwareUpdate with Eq::{not_equal}

///|
pub extend SoftwareUpdate with Debug::{to_repr}

///|
pub extend SoftwareUpdate with Default::{default}

///|
pub extend SoftwareUpdate with @lib.Sized::{size_of}

///|
pub extend SoftwareUpdate with @lib.Read::{read, read_with_limit}

///|
pub extend SoftwareUpdate with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FetchLocalAddr {
  mut socket_addr : Bytes
  mut relay_server : String
  mut socket_addr_v6 : Bytes
  mut control_permissions : ControlPermissions?
  mut controlled_context : ControlledContext?
}

///|
pub impl @lib.Sized for FetchLocalAddr with fn size_of(self) {
  let mut size = 0U
  if self.socket_addr != Default::default() {
    size += @lib.size_of_length_delimited_field(
      1U,
      @lib.size_of(self.socket_addr),
    )
  }
  if self.relay_server != Default::default() {
    size += @lib.size_of_length_delimited_field(
      2U,
      @lib.size_of(self.relay_server),
    )
  }
  if self.socket_addr_v6 != Default::default() {
    size += @lib.size_of_length_delimited_field(
      3U,
      @lib.size_of(self.socket_addr_v6),
    )
  }
  if self.control_permissions is Some(v) {
    size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v))
  }
  if self.controlled_context is Some(v) {
    size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v))
  }
  size
}

///|
pub impl Default for FetchLocalAddr with fn default() -> FetchLocalAddr {
  FetchLocalAddr::{
    socket_addr: Default::default(),
    relay_server: Default::default(),
    socket_addr_v6: Default::default(),
    control_permissions: None,
    controlled_context: None,
  }
}

///|
#alias(new, deprecated)
pub fn FetchLocalAddr::FetchLocalAddr(
  socket_addr : Bytes,
  relay_server : String,
  socket_addr_v6 : Bytes,
  control_permissions? : ControlPermissions,
  controlled_context? : ControlledContext,
) -> FetchLocalAddr {
  FetchLocalAddr::{
    socket_addr,
    relay_server,
    socket_addr_v6,
    control_permissions,
    controlled_context,
  }
}

///|
pub impl @lib.Read for FetchLocalAddr with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FetchLocalAddr raise {
  let msg : FetchLocalAddr = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.socket_addr = reader |> @lib.read_bytes()
      (2, _) => msg.relay_server = reader |> @lib.read_string()
      (3, _) => msg.socket_addr_v6 = reader |> @lib.read_bytes()
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.control_permissions = (
            reader |> @lib.read_message() : ControlPermissions)
          |> Some
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.controlled_context = (
            reader |> @lib.read_message() : ControlledContext)
          |> Some
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for FetchLocalAddr with fn write(
  self : FetchLocalAddr,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.socket_addr != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(self.socket_addr)
  }
  if self.relay_server != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.relay_server)
  }
  if self.socket_addr_v6 != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_bytes(self.socket_addr_v6)
  }
  if self.control_permissions is Some(v) {
    writer |> @lib.write_varint(34UL)
    writer |> @lib.write_message(v)
  }
  if self.controlled_context is Some(v) {
    writer |> @lib.write_varint(42UL)
    writer |> @lib.write_message(v)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FetchLocalAddr with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FetchLocalAddr with Eq::{not_equal}

///|
pub extend FetchLocalAddr with Debug::{to_repr}

///|
pub extend FetchLocalAddr with Default::{default}

///|
pub extend FetchLocalAddr with @lib.Sized::{size_of}

///|
pub extend FetchLocalAddr with @lib.Read::{read, read_with_limit}

///|
pub extend FetchLocalAddr with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct LocalAddr {
  mut socket_addr : Bytes
  mut local_addr : Bytes
  mut relay_server : String
  mut id : String
  mut version : String
  mut socket_addr_v6 : Bytes
}

///|
pub impl @lib.Sized for LocalAddr with fn size_of(self) {
  let mut size = 0U
  if self.socket_addr != Default::default() {
    size += @lib.size_of_length_delimited_field(
      1U,
      @lib.size_of(self.socket_addr),
    )
  }
  if self.local_addr != Default::default() {
    size += @lib.size_of_length_delimited_field(
      2U,
      @lib.size_of(self.local_addr),
    )
  }
  if self.relay_server != Default::default() {
    size += @lib.size_of_length_delimited_field(
      3U,
      @lib.size_of(self.relay_server),
    )
  }
  if self.id != Default::default() {
    size += @lib.size_of_length_delimited_field(4U, @lib.size_of(self.id))
  }
  if self.version != Default::default() {
    size += @lib.size_of_length_delimited_field(5U, @lib.size_of(self.version))
  }
  if self.socket_addr_v6 != Default::default() {
    size += @lib.size_of_length_delimited_field(
      6U,
      @lib.size_of(self.socket_addr_v6),
    )
  }
  size
}

///|
pub impl Default for LocalAddr with fn default() -> LocalAddr {
  LocalAddr::{
    socket_addr: Default::default(),
    local_addr: Default::default(),
    relay_server: Default::default(),
    id: Default::default(),
    version: Default::default(),
    socket_addr_v6: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn LocalAddr::LocalAddr(
  socket_addr : Bytes,
  local_addr : Bytes,
  relay_server : String,
  id : String,
  version : String,
  socket_addr_v6 : Bytes,
) -> LocalAddr {
  LocalAddr::{
    socket_addr,
    local_addr,
    relay_server,
    id,
    version,
    socket_addr_v6,
  }
}

///|
pub impl @lib.Read for LocalAddr with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> LocalAddr raise {
  let msg : LocalAddr = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.socket_addr = reader |> @lib.read_bytes()
      (2, _) => msg.local_addr = reader |> @lib.read_bytes()
      (3, _) => msg.relay_server = reader |> @lib.read_string()
      (4, _) => msg.id = reader |> @lib.read_string()
      (5, _) => msg.version = reader |> @lib.read_string()
      (6, _) => msg.socket_addr_v6 = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for LocalAddr with fn write(
  self : LocalAddr,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.socket_addr != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(self.socket_addr)
  }
  if self.local_addr != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_bytes(self.local_addr)
  }
  if self.relay_server != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.relay_server)
  }
  if self.id != Default::default() {
    writer |> @lib.write_varint(34UL)
    writer |> @lib.write_string(self.id)
  }
  if self.version != Default::default() {
    writer |> @lib.write_varint(42UL)
    writer |> @lib.write_string(self.version)
  }
  if self.socket_addr_v6 != Default::default() {
    writer |> @lib.write_varint(50UL)
    writer |> @lib.write_bytes(self.socket_addr_v6)
  }
}

///|
#deprecated("Use `==` instead")
pub extend LocalAddr with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend LocalAddr with Eq::{not_equal}

///|
pub extend LocalAddr with Debug::{to_repr}

///|
pub extend LocalAddr with Default::{default}

///|
pub extend LocalAddr with @lib.Sized::{size_of}

///|
pub extend LocalAddr with @lib.Read::{read, read_with_limit}

///|
pub extend LocalAddr with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PeerDiscovery {
  mut cmd : String
  mut mac : String
  mut id : String
  mut username : String
  mut hostname : String
  mut platform : String
  mut misc : String
}

///|
pub impl @lib.Sized for PeerDiscovery with fn size_of(self) {
  let mut size = 0U
  if self.cmd != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.cmd))
  }
  if self.mac != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.mac))
  }
  if self.id != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.id))
  }
  if self.username != Default::default() {
    size += @lib.size_of_length_delimited_field(4U, @lib.size_of(self.username))
  }
  if self.hostname != Default::default() {
    size += @lib.size_of_length_delimited_field(5U, @lib.size_of(self.hostname))
  }
  if self.platform != Default::default() {
    size += @lib.size_of_length_delimited_field(6U, @lib.size_of(self.platform))
  }
  if self.misc != Default::default() {
    size += @lib.size_of_length_delimited_field(7U, @lib.size_of(self.misc))
  }
  size
}

///|
pub impl Default for PeerDiscovery with fn default() -> PeerDiscovery {
  PeerDiscovery::{
    cmd: Default::default(),
    mac: Default::default(),
    id: Default::default(),
    username: Default::default(),
    hostname: Default::default(),
    platform: Default::default(),
    misc: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn PeerDiscovery::PeerDiscovery(
  cmd : String,
  mac : String,
  id : String,
  username : String,
  hostname : String,
  platform : String,
  misc : String,
) -> PeerDiscovery {
  PeerDiscovery::{ cmd, mac, id, username, hostname, platform, misc, }
}

///|
pub impl @lib.Read for PeerDiscovery with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PeerDiscovery raise {
  let msg : PeerDiscovery = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.cmd = reader |> @lib.read_string()
      (2, _) => msg.mac = reader |> @lib.read_string()
      (3, _) => msg.id = reader |> @lib.read_string()
      (4, _) => msg.username = reader |> @lib.read_string()
      (5, _) => msg.hostname = reader |> @lib.read_string()
      (6, _) => msg.platform = reader |> @lib.read_string()
      (7, _) => msg.misc = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for PeerDiscovery with fn write(
  self : PeerDiscovery,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.cmd != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.cmd)
  }
  if self.mac != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.mac)
  }
  if self.id != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.id)
  }
  if self.username != Default::default() {
    writer |> @lib.write_varint(34UL)
    writer |> @lib.write_string(self.username)
  }
  if self.hostname != Default::default() {
    writer |> @lib.write_varint(42UL)
    writer |> @lib.write_string(self.hostname)
  }
  if self.platform != Default::default() {
    writer |> @lib.write_varint(50UL)
    writer |> @lib.write_string(self.platform)
  }
  if self.misc != Default::default() {
    writer |> @lib.write_varint(58UL)
    writer |> @lib.write_string(self.misc)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PeerDiscovery with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PeerDiscovery with Eq::{not_equal}

///|
pub extend PeerDiscovery with Debug::{to_repr}

///|
pub extend PeerDiscovery with Default::{default}

///|
pub extend PeerDiscovery with @lib.Sized::{size_of}

///|
pub extend PeerDiscovery with @lib.Read::{read, read_with_limit}

///|
pub extend PeerDiscovery with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct OnlineRequest {
  mut id : String
  mut peers : Array[String]
}

///|
pub impl @lib.Sized for OnlineRequest with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.id))
  }
  for s in self.peers {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(s))
  }
  size
}

///|
pub impl Default for OnlineRequest with fn default() -> OnlineRequest {
  OnlineRequest::{ id: Default::default(), peers: [], }
}

///|
#alias(new, deprecated)
pub fn OnlineRequest::OnlineRequest(
  id : String,
  peers : Array[String],
) -> OnlineRequest {
  OnlineRequest::{ id, peers, }
}

///|
pub impl @lib.Read for OnlineRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> OnlineRequest raise {
  let msg : OnlineRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_string()
      (2, _) => msg.peers.push(reader |> @lib.read_string())
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for OnlineRequest with fn write(
  self : OnlineRequest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.id)
  }
  for item in self.peers {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(item)
  }
}

///|
#deprecated("Use `==` instead")
pub extend OnlineRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend OnlineRequest with Eq::{not_equal}

///|
pub extend OnlineRequest with Debug::{to_repr}

///|
pub extend OnlineRequest with Default::{default}

///|
pub extend OnlineRequest with @lib.Sized::{size_of}

///|
pub extend OnlineRequest with @lib.Read::{read, read_with_limit}

///|
pub extend OnlineRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct OnlineResponse {
  mut states : Bytes
}

///|
pub impl @lib.Sized for OnlineResponse with fn size_of(self) {
  let mut size = 0U
  if self.states != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.states))
  }
  size
}

///|
pub impl Default for OnlineResponse with fn default() -> OnlineResponse {
  OnlineResponse::{ states: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn OnlineResponse::OnlineResponse(states : Bytes) -> OnlineResponse {
  OnlineResponse::{ states, }
}

///|
pub impl @lib.Read for OnlineResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> OnlineResponse raise {
  let msg : OnlineResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.states = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for OnlineResponse with fn write(
  self : OnlineResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.states != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(self.states)
  }
}

///|
#deprecated("Use `==` instead")
pub extend OnlineResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend OnlineResponse with Eq::{not_equal}

///|
pub extend OnlineResponse with Debug::{to_repr}

///|
pub extend OnlineResponse with Default::{default}

///|
pub extend OnlineResponse with @lib.Sized::{size_of}

///|
pub extend OnlineResponse with @lib.Read::{read, read_with_limit}

///|
pub extend OnlineResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct KeyExchange {
  mut keys : Array[Bytes]
  mut version : UInt32
  mut signed_params : Bytes
}

///|
pub impl @lib.Sized for KeyExchange with fn size_of(self) {
  let mut size = 0U
  for s in self.keys {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(s))
  }
  if self.version != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.version))
  }
  if self.signed_params != Default::default() {
    size += @lib.size_of_length_delimited_field(
      3U,
      @lib.size_of(self.signed_params),
    )
  }
  size
}

///|
pub impl Default for KeyExchange with fn default() -> KeyExchange {
  KeyExchange::{
    keys: [],
    version: Default::default(),
    signed_params: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn KeyExchange::KeyExchange(
  keys : Array[Bytes],
  version : UInt32,
  signed_params : Bytes,
) -> KeyExchange {
  KeyExchange::{ keys, version, signed_params, }
}

///|
pub impl @lib.Read for KeyExchange with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> KeyExchange raise {
  let msg : KeyExchange = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.keys.push(reader |> @lib.read_bytes())
      (2, _) => msg.version = reader |> @lib.read_uint32()
      (3, _) => msg.signed_params = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for KeyExchange with fn write(
  self : KeyExchange,
  writer : &@lib.Writer,
) -> Unit raise {
  for item in self.keys {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(item)
  }
  if self.version != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_uint32(self.version)
  }
  if self.signed_params != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_bytes(self.signed_params)
  }
}

///|
#deprecated("Use `==` instead")
pub extend KeyExchange with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend KeyExchange with Eq::{not_equal}

///|
pub extend KeyExchange with Debug::{to_repr}

///|
pub extend KeyExchange with Default::{default}

///|
pub extend KeyExchange with @lib.Sized::{size_of}

///|
pub extend KeyExchange with @lib.Read::{read, read_with_limit}

///|
pub extend KeyExchange with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct KxParams {
  mut pk : Bytes
  mut version : UInt32
}

///|
pub impl @lib.Sized for KxParams with fn size_of(self) {
  let mut size = 0U
  if self.pk != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.pk))
  }
  if self.version != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.version))
  }
  size
}

///|
pub impl Default for KxParams with fn default() -> KxParams {
  KxParams::{ pk: Default::default(), version: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn KxParams::KxParams(pk : Bytes, version : UInt32) -> KxParams {
  KxParams::{ pk, version, }
}

///|
pub impl @lib.Read for KxParams with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> KxParams raise {
  let msg : KxParams = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.pk = reader |> @lib.read_bytes()
      (2, _) => msg.version = reader |> @lib.read_uint32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for KxParams with fn write(
  self : KxParams,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.pk != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(self.pk)
  }
  if self.version != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_uint32(self.version)
  }
}

///|
#deprecated("Use `==` instead")
pub extend KxParams with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend KxParams with Eq::{not_equal}

///|
pub extend KxParams with Debug::{to_repr}

///|
pub extend KxParams with Default::{default}

///|
pub extend KxParams with @lib.Sized::{size_of}

///|
pub extend KxParams with @lib.Read::{read, read_with_limit}

///|
pub extend KxParams with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct HealthCheck {
  mut token : String
}

///|
pub impl @lib.Sized for HealthCheck with fn size_of(self) {
  let mut size = 0U
  if self.token != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.token))
  }
  size
}

///|
pub impl Default for HealthCheck with fn default() -> HealthCheck {
  HealthCheck::{ token: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn HealthCheck::HealthCheck(token : String) -> HealthCheck {
  HealthCheck::{ token, }
}

///|
pub impl @lib.Read for HealthCheck with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> HealthCheck raise {
  let msg : HealthCheck = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.token = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for HealthCheck with fn write(
  self : HealthCheck,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.token != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.token)
  }
}

///|
#deprecated("Use `==` instead")
pub extend HealthCheck with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend HealthCheck with Eq::{not_equal}

///|
pub extend HealthCheck with Debug::{to_repr}

///|
pub extend HealthCheck with Default::{default}

///|
pub extend HealthCheck with @lib.Sized::{size_of}

///|
pub extend HealthCheck with @lib.Read::{read, read_with_limit}

///|
pub extend HealthCheck with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct HeaderEntry {
  mut name : String
  mut value : String
}

///|
pub impl @lib.Sized for HeaderEntry with fn size_of(self) {
  let mut size = 0U
  if self.name != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.name))
  }
  if self.value != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.value))
  }
  size
}

///|
pub impl Default for HeaderEntry with fn default() -> HeaderEntry {
  HeaderEntry::{ name: Default::default(), value: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn HeaderEntry::HeaderEntry(name : String, value : String) -> HeaderEntry {
  HeaderEntry::{ name, value, }
}

///|
pub impl @lib.Read for HeaderEntry with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> HeaderEntry raise {
  let msg : HeaderEntry = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.name = reader |> @lib.read_string()
      (2, _) => msg.value = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for HeaderEntry with fn write(
  self : HeaderEntry,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.name != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.name)
  }
  if self.value != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.value)
  }
}

///|
#deprecated("Use `==` instead")
pub extend HeaderEntry with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend HeaderEntry with Eq::{not_equal}

///|
pub extend HeaderEntry with Debug::{to_repr}

///|
pub extend HeaderEntry with Default::{default}

///|
pub extend HeaderEntry with @lib.Sized::{size_of}

///|
pub extend HeaderEntry with @lib.Read::{read, read_with_limit}

///|
pub extend HeaderEntry with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct HttpProxyRequest {
  mut method_ : String
  mut path : String
  mut headers : Array[HeaderEntry]
  mut body : Bytes
}

///|
pub impl @lib.Sized for HttpProxyRequest with fn size_of(self) {
  let mut size = 0U
  if self.method_ != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.method_))
  }
  if self.path != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.path))
  }
  for s in self.headers {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(s))
  }
  if self.body != Default::default() {
    size += @lib.size_of_length_delimited_field(4U, @lib.size_of(self.body))
  }
  size
}

///|
pub impl Default for HttpProxyRequest with fn default() -> HttpProxyRequest {
  HttpProxyRequest::{
    method_: Default::default(),
    path: Default::default(),
    headers: [],
    body: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn HttpProxyRequest::HttpProxyRequest(
  method_ : String,
  path : String,
  headers : Array[HeaderEntry],
  body : Bytes,
) -> HttpProxyRequest {
  HttpProxyRequest::{ method_, path, headers, body, }
}

///|
pub impl @lib.Read for HttpProxyRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> HttpProxyRequest raise {
  let msg : HttpProxyRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.method_ = reader |> @lib.read_string()
      (2, _) => msg.path = reader |> @lib.read_string()
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.headers.push((reader |> @lib.read_message() : HeaderEntry))
      (4, _) => msg.body = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for HttpProxyRequest with fn write(
  self : HttpProxyRequest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.method_ != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.method_)
  }
  if self.path != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.path)
  }
  for item in self.headers {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_message(item)
  }
  if self.body != Default::default() {
    writer |> @lib.write_varint(34UL)
    writer |> @lib.write_bytes(self.body)
  }
}

///|
#deprecated("Use `==` instead")
pub extend HttpProxyRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend HttpProxyRequest with Eq::{not_equal}

///|
pub extend HttpProxyRequest with Debug::{to_repr}

///|
pub extend HttpProxyRequest with Default::{default}

///|
pub extend HttpProxyRequest with @lib.Sized::{size_of}

///|
pub extend HttpProxyRequest with @lib.Read::{read, read_with_limit}

///|
pub extend HttpProxyRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct HttpProxyResponse {
  mut status : Int32
  mut headers : Array[HeaderEntry]
  mut body : Bytes
  mut error : String
}

///|
pub impl @lib.Sized for HttpProxyResponse with fn size_of(self) {
  let mut size = 0U
  if self.status != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.status))
  }
  for s in self.headers {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(s))
  }
  if self.body != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.body))
  }
  if self.error != Default::default() {
    size += @lib.size_of_length_delimited_field(4U, @lib.size_of(self.error))
  }
  size
}

///|
pub impl Default for HttpProxyResponse with fn default() -> HttpProxyResponse {
  HttpProxyResponse::{
    status: Default::default(),
    headers: [],
    body: Default::default(),
    error: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn HttpProxyResponse::HttpProxyResponse(
  status : Int32,
  headers : Array[HeaderEntry],
  body : Bytes,
  error : String,
) -> HttpProxyResponse {
  HttpProxyResponse::{ status, headers, body, error, }
}

///|
pub impl @lib.Read for HttpProxyResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> HttpProxyResponse raise {
  let msg : HttpProxyResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.status = reader |> @lib.read_int32()
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.headers.push((reader |> @lib.read_message() : HeaderEntry))
      (3, _) => msg.body = reader |> @lib.read_bytes()
      (4, _) => msg.error = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for HttpProxyResponse with fn write(
  self : HttpProxyResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.status != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.status)
  }
  for item in self.headers {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_message(item)
  }
  if self.body != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_bytes(self.body)
  }
  if self.error != Default::default() {
    writer |> @lib.write_varint(34UL)
    writer |> @lib.write_string(self.error)
  }
}

///|
#deprecated("Use `==` instead")
pub extend HttpProxyResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend HttpProxyResponse with Eq::{not_equal}

///|
pub extend HttpProxyResponse with Debug::{to_repr}

///|
pub extend HttpProxyResponse with Default::{default}

///|
pub extend HttpProxyResponse with @lib.Sized::{size_of}

///|
pub extend HttpProxyResponse with @lib.Read::{read, read_with_limit}

///|
pub extend HttpProxyResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct IceCandidate {
  mut id : String
  mut socket_addr : Bytes
  mut session_key : String
  mut candidate : String
}

///|
pub impl @lib.Sized for IceCandidate with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.id))
  }
  if self.socket_addr != Default::default() {
    size += @lib.size_of_length_delimited_field(
      2U,
      @lib.size_of(self.socket_addr),
    )
  }
  if self.session_key != Default::default() {
    size += @lib.size_of_length_delimited_field(
      3U,
      @lib.size_of(self.session_key),
    )
  }
  if self.candidate != Default::default() {
    size += @lib.size_of_length_delimited_field(
      4U,
      @lib.size_of(self.candidate),
    )
  }
  size
}

///|
pub impl Default for IceCandidate with fn default() -> IceCandidate {
  IceCandidate::{
    id: Default::default(),
    socket_addr: Default::default(),
    session_key: Default::default(),
    candidate: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn IceCandidate::IceCandidate(
  id : String,
  socket_addr : Bytes,
  session_key : String,
  candidate : String,
) -> IceCandidate {
  IceCandidate::{ id, socket_addr, session_key, candidate, }
}

///|
pub impl @lib.Read for IceCandidate with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> IceCandidate raise {
  let msg : IceCandidate = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_string()
      (2, _) => msg.socket_addr = reader |> @lib.read_bytes()
      (3, _) => msg.session_key = reader |> @lib.read_string()
      (4, _) => msg.candidate = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for IceCandidate with fn write(
  self : IceCandidate,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.id)
  }
  if self.socket_addr != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_bytes(self.socket_addr)
  }
  if self.session_key != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.session_key)
  }
  if self.candidate != Default::default() {
    writer |> @lib.write_varint(34UL)
    writer |> @lib.write_string(self.candidate)
  }
}

///|
#deprecated("Use `==` instead")
pub extend IceCandidate with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend IceCandidate with Eq::{not_equal}

///|
pub extend IceCandidate with Debug::{to_repr}

///|
pub extend IceCandidate with Default::{default}

///|
pub extend IceCandidate with @lib.Sized::{size_of}

///|
pub extend IceCandidate with @lib.Read::{read, read_with_limit}

///|
pub extend IceCandidate with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct RendezvousMessage {
  mut union : RendezvousMessage_Union
}

///|
#derive(Eq, Debug)
pub(all) enum RendezvousMessage_Union {
  RegisterPeer(RegisterPeer)
  RegisterPeerResponse(RegisterPeerResponse)
  PunchHoleRequest(PunchHoleRequest)
  PunchHole(PunchHole)
  PunchHoleSent(PunchHoleSent)
  PunchHoleResponse(PunchHoleResponse)
  FetchLocalAddr(FetchLocalAddr)
  LocalAddr(LocalAddr)
  ConfigureUpdate(ConfigUpdate)
  RegisterPk(RegisterPk)
  RegisterPkResponse(RegisterPkResponse)
  SoftwareUpdate(SoftwareUpdate)
  RequestRelay(RequestRelay)
  RelayResponse(RelayResponse)
  TestNatRequest(TestNatRequest)
  TestNatResponse(TestNatResponse)
  PeerDiscovery(PeerDiscovery)
  OnlineRequest(OnlineRequest)
  OnlineResponse(OnlineResponse)
  KeyExchange(KeyExchange)
  Hc(HealthCheck)
  HttpProxyRequest(HttpProxyRequest)
  HttpProxyResponse(HttpProxyResponse)
  IceCandidate(IceCandidate)
  NotSet
}

///|
pub impl Default for RendezvousMessage_Union with fn default() -> RendezvousMessage_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend RendezvousMessage_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend RendezvousMessage_Union with Eq::{not_equal}

///|
pub extend RendezvousMessage_Union with Debug::{to_repr}

///|
pub extend RendezvousMessage_Union with Default::{default}

///|
pub impl @lib.Sized for RendezvousMessage with fn size_of(self) {
  let mut size = 0U
  match self.union {
    RegisterPeer(v) =>
      size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v))
    RegisterPeerResponse(v) =>
      size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v))
    PunchHoleRequest(v) =>
      size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v))
    PunchHole(v) =>
      size += @lib.size_of_length_delimited_field(9U, @lib.size_of(v))
    PunchHoleSent(v) =>
      size += @lib.size_of_length_delimited_field(10U, @lib.size_of(v))
    PunchHoleResponse(v) =>
      size += @lib.size_of_length_delimited_field(11U, @lib.size_of(v))
    FetchLocalAddr(v) =>
      size += @lib.size_of_length_delimited_field(12U, @lib.size_of(v))
    LocalAddr(v) =>
      size += @lib.size_of_length_delimited_field(13U, @lib.size_of(v))
    ConfigureUpdate(v) =>
      size += @lib.size_of_length_delimited_field(14U, @lib.size_of(v))
    RegisterPk(v) =>
      size += @lib.size_of_length_delimited_field(15U, @lib.size_of(v))
    RegisterPkResponse(v) =>
      size += @lib.size_of_length_delimited_field(16U, @lib.size_of(v))
    SoftwareUpdate(v) =>
      size += @lib.size_of_length_delimited_field(17U, @lib.size_of(v))
    RequestRelay(v) =>
      size += @lib.size_of_length_delimited_field(18U, @lib.size_of(v))
    RelayResponse(v) =>
      size += @lib.size_of_length_delimited_field(19U, @lib.size_of(v))
    TestNatRequest(v) =>
      size += @lib.size_of_length_delimited_field(20U, @lib.size_of(v))
    TestNatResponse(v) =>
      size += @lib.size_of_length_delimited_field(21U, @lib.size_of(v))
    PeerDiscovery(v) =>
      size += @lib.size_of_length_delimited_field(22U, @lib.size_of(v))
    OnlineRequest(v) =>
      size += @lib.size_of_length_delimited_field(23U, @lib.size_of(v))
    OnlineResponse(v) =>
      size += @lib.size_of_length_delimited_field(24U, @lib.size_of(v))
    KeyExchange(v) =>
      size += @lib.size_of_length_delimited_field(25U, @lib.size_of(v))
    Hc(v) => size += @lib.size_of_length_delimited_field(26U, @lib.size_of(v))
    HttpProxyRequest(v) =>
      size += @lib.size_of_length_delimited_field(27U, @lib.size_of(v))
    HttpProxyResponse(v) =>
      size += @lib.size_of_length_delimited_field(28U, @lib.size_of(v))
    IceCandidate(v) =>
      size += @lib.size_of_length_delimited_field(29U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for RendezvousMessage with fn default() -> RendezvousMessage {
  RendezvousMessage::{ union: RendezvousMessage_Union::NotSet, }
}

///|
#alias(new, deprecated)
pub fn RendezvousMessage::RendezvousMessage(
  union~ : RendezvousMessage_Union = RendezvousMessage_Union::NotSet,
) -> RendezvousMessage {
  RendezvousMessage::{ union, }
}

///|
pub impl @lib.Read for RendezvousMessage with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> RendezvousMessage raise {
  let msg : RendezvousMessage = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : RegisterPeer)
          |> RendezvousMessage_Union::RegisterPeer
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : RegisterPeerResponse)
          |> RendezvousMessage_Union::RegisterPeerResponse
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PunchHoleRequest)
          |> RendezvousMessage_Union::PunchHoleRequest
      (9, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PunchHole)
          |> RendezvousMessage_Union::PunchHole
      (10, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PunchHoleSent)
          |> RendezvousMessage_Union::PunchHoleSent
      (11, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PunchHoleResponse)
          |> RendezvousMessage_Union::PunchHoleResponse
      (12, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FetchLocalAddr)
          |> RendezvousMessage_Union::FetchLocalAddr
      (13, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : LocalAddr)
          |> RendezvousMessage_Union::LocalAddr
      (14, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : ConfigUpdate)
          |> RendezvousMessage_Union::ConfigureUpdate
      (15, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : RegisterPk)
          |> RendezvousMessage_Union::RegisterPk
      (16, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : RegisterPkResponse)
          |> RendezvousMessage_Union::RegisterPkResponse
      (17, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : SoftwareUpdate)
          |> RendezvousMessage_Union::SoftwareUpdate
      (18, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : RequestRelay)
          |> RendezvousMessage_Union::RequestRelay
      (19, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : RelayResponse)
          |> RendezvousMessage_Union::RelayResponse
      (20, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TestNatRequest)
          |> RendezvousMessage_Union::TestNatRequest
      (21, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TestNatResponse)
          |> RendezvousMessage_Union::TestNatResponse
      (22, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PeerDiscovery)
          |> RendezvousMessage_Union::PeerDiscovery
      (23, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : OnlineRequest)
          |> RendezvousMessage_Union::OnlineRequest
      (24, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : OnlineResponse)
          |> RendezvousMessage_Union::OnlineResponse
      (25, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : KeyExchange)
          |> RendezvousMessage_Union::KeyExchange
      (26, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : HealthCheck)
          |> RendezvousMessage_Union::Hc
      (27, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : HttpProxyRequest)
          |> RendezvousMessage_Union::HttpProxyRequest
      (28, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : HttpProxyResponse)
          |> RendezvousMessage_Union::HttpProxyResponse
      (29, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : IceCandidate)
          |> RendezvousMessage_Union::IceCandidate
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for RendezvousMessage with fn write(
  self : RendezvousMessage,
  writer : &@lib.Writer,
) -> Unit raise {
  match self.union {
    RendezvousMessage_Union::RegisterPeer(v) => {
      writer |> @lib.write_varint(50UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::RegisterPeerResponse(v) => {
      writer |> @lib.write_varint(58UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::PunchHoleRequest(v) => {
      writer |> @lib.write_varint(66UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::PunchHole(v) => {
      writer |> @lib.write_varint(74UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::PunchHoleSent(v) => {
      writer |> @lib.write_varint(82UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::PunchHoleResponse(v) => {
      writer |> @lib.write_varint(90UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::FetchLocalAddr(v) => {
      writer |> @lib.write_varint(98UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::LocalAddr(v) => {
      writer |> @lib.write_varint(106UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::ConfigureUpdate(v) => {
      writer |> @lib.write_varint(114UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::RegisterPk(v) => {
      writer |> @lib.write_varint(122UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::RegisterPkResponse(v) => {
      writer |> @lib.write_varint(130UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::SoftwareUpdate(v) => {
      writer |> @lib.write_varint(138UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::RequestRelay(v) => {
      writer |> @lib.write_varint(146UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::RelayResponse(v) => {
      writer |> @lib.write_varint(154UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::TestNatRequest(v) => {
      writer |> @lib.write_varint(162UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::TestNatResponse(v) => {
      writer |> @lib.write_varint(170UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::PeerDiscovery(v) => {
      writer |> @lib.write_varint(178UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::OnlineRequest(v) => {
      writer |> @lib.write_varint(186UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::OnlineResponse(v) => {
      writer |> @lib.write_varint(194UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::KeyExchange(v) => {
      writer |> @lib.write_varint(202UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::Hc(v) => {
      writer |> @lib.write_varint(210UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::HttpProxyRequest(v) => {
      writer |> @lib.write_varint(218UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::HttpProxyResponse(v) => {
      writer |> @lib.write_varint(226UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::IceCandidate(v) => {
      writer |> @lib.write_varint(234UL)
      writer |> @lib.write_message(v)
    }
    RendezvousMessage_Union::NotSet => ()
  }
}

///|
#deprecated("Use `==` instead")
pub extend RendezvousMessage with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend RendezvousMessage with Eq::{not_equal}

///|
pub extend RendezvousMessage with Debug::{to_repr}

///|
pub extend RendezvousMessage with Default::{default}

///|
pub extend RendezvousMessage with @lib.Sized::{size_of}

///|
pub extend RendezvousMessage with @lib.Read::{read, read_with_limit}

///|
pub extend RendezvousMessage with @lib.Write::{write}
