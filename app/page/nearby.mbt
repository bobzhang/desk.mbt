///|
/// Machines in the network, to pick one instead of typing where it is.
fn nearby(model : Model, emit : @rabbita.Emit[Msg]) -> Html {
  let { looked, looking, machines, } = model.nearby
  div(class="nearby", [
    div(class="nearby-head", [
      button(
        id="find-nearby",
        type_="button",
        disabled=!model.linked || looking,
        on_click=emit(LookPressed),
        if looking {
          "Looking…"
        } else {
          "Find machines nearby"
        },
      ),
    ]),
    if machines.is_empty() {
      @html.nothing
    } else {
      @html.ul(
        id="nearby",
        Map(
          [
            for i, machine in machines => {
              (
                "\{machine.address} \{machine.id}",
                @html.li([
                  button(
                    id="nearby-\{i}",
                    type_="button",
                    on_click=emit(NearbyPicked(machine)),
                    [
                      @html.strong(@logic.nearby_name(machine)),
                      span(class="hint", model.nearby_details(machine)),
                    ],
                  ),
                ]),
              )
            }
          ],
        ),
      )
    },
    // Always there, so that screen readers announce it.
    p(
      id="nearby-state",
      class="hint",
      attrs=Attrs::build().role("status"),
      if !looked || looking {
        ""
      } else if machines.is_empty() {
        "Nothing found. The other machine must be on this network, and either have RustDesk or let viewers connect by its address. macOS must allow the local network to desk, or to the app that you started desk from: System Settings, Privacy & Security, Local Network."
      } else {
        "These names are what the machines say themselves."
      },
    ),
  ])
}
