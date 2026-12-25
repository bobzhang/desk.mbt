///|
/// What this app shares, and what macOS allows it.
pub(all) struct Station {
  /// Which of these macOS does not allow. It must not make macOS ask.
  missing : () -> Array[@link.Permission]
  /// Has macOS ask the user.
  ask : (@link.Permission) -> Unit
  /// `None` if the screen cannot be recorded. This must not make macOS ask.
  open : () -> (&@desk_host.Desktop, @hosting.Permissions)?
  /// Where viewers come that connect by address, 0 for any port.
  port : UInt16
  /// Only this Mac itself can connect by address.
  only_here : Bool
  /// Where it answers those who look for machines in the network, 0 for any port.
  nearby_port : UInt16
  /// Where to look for other machines, instead of asking the whole network.
  look_at : Array[String]?
}

///|
/// This Mac's screen, mouse and keyboard.
pub fn Station::mac() -> Station {
  {
    missing: () => {
      [
        ..if @media.may_record() {
          []
        } else {
          [@link.Permission::ScreenRecording]
        },
        ..if @system.may_control() {
          []
        } else {
          [@link.Permission::Accessibility]
        },
      ]
    },
    ask: permission => {
      match permission {
        ScreenRecording => @media.ask_to_record() |> ignore
        Accessibility => @system.ask_to_control() |> ignore
      }
    },
    open: () => @mac.open_desktop(pattern=false, ask=false),
    port: @net.DIRECT_PORT,
    only_here: false,
    nearby_port: @net.NEARBY_PORT,
    look_at: None,
  }
}

///|
/// A moving pattern instead of the screen, for tests: what viewers do to it is
/// only printed. By address only this Mac can connect, and only `look_at` is
/// asked for other machines. It behaves as if macOS did not allow what is
/// `denied`, until asked.
pub fn Station::pattern(
  denied~ : Array[@link.Permission] = [],
  look_at~ : Array[String] = [],
) -> Station {
  let denied = denied.copy()
  {
    missing: () => denied.copy(),
    ask: permission => denied.retain(other => other != permission),
    open: () => {
      guard !denied.contains(ScreenRecording) &&
        @mac.open_desktop(pattern=true, ask=false)
        is Some((desktop, permissions)) else {
        return None
      }
      let keyboard = !denied.contains(Accessibility)
      Some((desktop, { ..permissions, keyboard, }))
    },
    port: 0,
    only_here: true,
    nearby_port: 0,
    look_at: Some(look_at),
  }
}
