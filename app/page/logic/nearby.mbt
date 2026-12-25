///|
/// Looking for machines in the network.
#derive(Eq, Debug)
pub(all) struct Nearby {
  /// Whether anybody looked yet.
  looked : Bool
  looking : Bool
  machines : Array[@link.Nearby]
}

///|
pub fn Nearby::Nearby() -> Nearby {
  { looked: false, looking: false, machines: [], }
}

///|
/// Fills in the form with a machine that was found. One without an ID can only be
/// reached by address.
fn Model::pick(self : Model, machine : @link.Nearby) -> Model {
  let model = { ..self, mistake: None, }
  if self.direct || !has_id(machine) {
    { ..model, direct: true, address: machine.address, }
  } else {
    { ..model, peer_id: machine.id, }
  }
}

///|
/// Whether a server can know it: the ID is not an address.
fn has_id(machine : @link.Nearby) -> Bool {
  !machine.id.contains(".") && !machine.id.contains(":")
}

///|
/// What to call it.
pub fn nearby_name(machine : @link.Nearby) -> String {
  if machine.hostname != "" {
    machine.hostname
  } else if has_id(machine) {
    group_id(machine.id)
  } else {
    machine.address
  }
}

///|
/// What tells it from others, and whether it may refuse the way that is chosen.
pub fn Model::nearby_details(self : Model, machine : @link.Nearby) -> String {
  let parts = []
  if machine.username != "" {
    parts.push(machine.username)
  }
  if machine.platform != "" {
    parts.push(machine.platform)
  }
  if has_id(machine) {
    parts.push("ID \{group_id(machine.id)}")
  }
  parts.push(machine.address)
  if !machine.is_direct && self.direct {
    parts.push("may not allow connections by address")
  }
  parts.join(", ")
}
