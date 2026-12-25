///|
/// The page to share this Mac, in place of the form to connect.
fn share_page(model : Model, emit : @rabbita.Emit[Msg]) -> Html {
  let share = model.share
  let tell = (msg : @logic.ShareMsg) => emit(Share(msg))
  let on = share.is_on()
  let sections : Map[String, Html] = Map([
    (
      "head",
      div(class="share-head", [
        @html.h1(id="share-title", "Share this Mac"),
        button(
          id="share-switch",
          class="switch",
          type_="button",
          disabled=!model.linked,
          on_click=tell(Switched),
          attrs=Attrs::build()
            .role("switch")
            .aria_checked(on.to_string())
            .aria_labelledby("share-title")
            .aria_describedby("share-status"),
          if on {
            "On"
          } else {
            "Off"
          },
        ),
      ]),
    ),
    (
      "status",
      p(id="share-status", attrs=Attrs::build().role("status"), share.status()),
    ),
  ])
  let mistake = match share.mistake {
    Some(("share-server" | "share-key", why)) => why
    _ => if share.now.state is Off(error~) { error } else { "" }
  }
  sections["error"] = error_line(mistake)
  for permission in share.now.missing {
    sections["missing-\{@logic.permission_name(permission)}"] = missing(
      model, permission, tell,
    )
  }
  if share.must_restart() {
    sections["restart"] = p(
      id="share-restart",
      class="warning",
      "macOS allows the mouse and keyboard now. Turn sharing off and on again to let viewers use them.",
    )
  }
  if on {
    sections["credentials"] = credentials(model, tell)
    sections["connected"] = connected(model, tell)
  } else {
    sections["server"] = share_server(share, tell)
  }
  sections["fixed"] = fixed_password(model, emit)
  sections["back"] = div(class="actions", [
    button(id="share-back", type_="button", on_click=tell(BackPressed), "Back"),
  ])
  // It takes the focus rather than the switch: the key that opened it may still
  // be down.
  div(id="share", class="card", attrs=Attrs::build().tabindex(-1), sections)
}

///|
/// What macOS does not allow, and a way to change that. Nothing else in the app
/// makes macOS ask.
fn missing(
  model : Model,
  permission : @link.Permission,
  tell : (@logic.ShareMsg) -> @rabbita.Cmd,
) -> Html {
  let name = @logic.permission_name(permission)
  let id = match permission {
    ScreenRecording => "allow-recording"
    Accessibility => "allow-control"
  }
  div(class="warning", [
    p([
      @html.strong("macOS does not allow \{name}. "),
      @html.text(@logic.permission_use(permission)),
    ]),
    div(class="actions", [
      button(
        id~,
        type_="button",
        disabled=!model.linked,
        on_click=tell(AllowPressed(permission)),
        "Have macOS ask",
      ),
    ]),
    p(
      class="hint",
      "If nothing appears, open System Settings, Privacy & Security, \{name}, and allow it there. You may have to quit this app and start it again.",
    ),
  ])
}

///|
/// What to tell someone who should connect.
fn credentials(model : Model, tell : (@logic.ShareMsg) -> @rabbita.Cmd) -> Html {
  let now = model.share.now
  div(class="box", [
    if now.id != "" {
      div(class="credential", [
        span(class="hint", "This Mac's ID"),
        @html.strong(id="share-id", class="code", @logic.group_id(now.id)),
      ])
    } else {
      @html.nothing
    },
    if now.address != "" {
      div(class="credential", [
        span(class="hint", "Address, not encrypted"),
        @html.strong(id="share-address", class="code", now.address),
      ])
    } else {
      @html.nothing
    },
    div(class="credential", [
      span(class="hint", "One-time password"),
      @html.strong(id="share-password", class="code", now.password),
      button(
        id="new-password",
        type_="button",
        disabled=!model.linked,
        on_click=tell(NewPasswordPressed),
        "New password",
      ),
    ]),
    p(
      class="hint",
      "It lets one viewer in, who then sees everything on the screen. After that a new one shows here. Without it, a viewer can ask, and you decide.",
    ),
    if now.server != "" {
      p(class="hint", "Server: \{now.server}")
    } else {
      @html.nothing
    },
  ])
}

///|
fn connected(model : Model, tell : (@logic.ShareMsg) -> @rabbita.Cmd) -> Html {
  let viewers = model.share.now.connected
  div(class="viewers", [
    @html.h2("Connected now"),
    if viewers.is_empty() {
      p(id="no-viewers", class="hint", "Nobody.")
    } else {
      @html.ul(
        id="viewers",
        Map(
          [
            for viewer in viewers => {
              let name = @logic.viewer_name(viewer)
              (
                viewer.number.to_string(),
                @html.li([
                  div(class="viewer", [
                    @html.strong(name),
                    span(
                      class="hint",
                      "ID \{@logic.group_id(viewer.id)}, from \{viewer.address}\{if viewer.files { ", for files" } else { "" }}",
                    ),
                  ]),
                  button(
                    id="disconnect-\{viewer.number}",
                    type_="button",
                    disabled=!model.linked,
                    on_click=tell(DisconnectPressed(viewer.number)),
                    attrs=Attrs::build().aria_label("Disconnect \{name}"),
                    "Disconnect",
                  ),
                ]),
              )
            }
          ],
        ),
      )
    },
  ])
}

///|
fn share_server(
  share : @logic.Share,
  tell : (@logic.ShareMsg) -> @rabbita.Cmd,
) -> Html {
  let text_field = (
    id,
    title : String,
    value,
    placeholder,
    typed : (String) -> @logic.ShareMsg,
  ) => {
    let attrs = Attrs::build()
      .attribute("spellcheck", "false")
      .attribute("autocapitalize", "off")
    if share.mistake is Some((field, _)) && field == id {
      attrs.aria_invalid("true").aria_describedby("error") |> ignore
    }
    div(class="field", [
      label(for_=id, title),
      @html.input(
        id~,
        value~,
        placeholder~,
        auto_complete="off",
        on_input=@cmd.Emit(value => tell(typed(value))),
        attrs~,
      ),
    ])
  }
  div(class="fields", [
    text_field("share-server", "Server", share.server, "rustdesk.example.com", value => {
      ServerTyped(value)
    }),
    text_field(
      "share-key",
      "Server key",
      share.key,
      "The server's public key",
      value => KeyTyped(value),
    ),
    if share.offered {
      p(
        id="share-offered",
        class="hint",
        "This is the server you connect to other machines with.",
      )
    } else {
      @html.nothing
    },
    label(class="hidden-files", [
      @html.input(
        id="share-direct",
        input_type=Checkbox,
        checked=share.direct,
        on_change=@cmd.Emit(_ => tell(DirectSwitched)),
        attrs=Attrs::build().aria_describedby("share-direct-hint"),
      ),
      @html.text("Let viewers connect by this Mac's address, too"),
    ]),
    p(
      id="share-direct-hint",
      class=if share.direct { "warning" } else { "hint" },
      "This needs no server, and the fields above can stay empty. But it is not encrypted: others in the same network could read and change everything, what is typed included. Only use it in a network you trust. Others there can also find this Mac by its name.",
    ),
  ])
}

///|
fn fixed_password(model : Model, emit : @rabbita.Emit[Msg]) -> Html {
  let share = model.share
  let tell = (msg : @logic.ShareMsg) => emit(Share(msg))
  guard share.choosing else {
    return div(class="fixed", [
      div([
        @html.h2("Fixed password"),
        p(
          id="fixed-state",
          class="hint",
          if share.now.fixed_password {
            "Set. Whoever has it can connect whenever sharing is on."
          } else {
            "None. With one, you can connect while nobody is at this Mac."
          },
        ),
      ]),
      button(
        id="choose-password",
        type_="button",
        disabled=!model.linked,
        on_click=tell(ChoosePressed),
        if share.now.fixed_password {
          "Change…"
        } else {
          "Set…"
        },
      ),
      if share.now.fixed_password {
        button(
          id="remove-password",
          type_="button",
          disabled=!model.linked,
          on_click=tell(RemovePressed),
          "Remove",
        )
      } else {
        @html.nothing
      },
    ])
  }
  let password_field = (id, title : String, hint) => {
    div(class="field", [
      label(for_=id, title),
      @html.input(
        id~,
        input_type=Password,
        auto_complete="new-password",
        attrs=Attrs::build()
          .aria_invalid(
            (share.mistake is Some((field, _)) && field == id).to_string(),
          )
          .aria_describedby(hint),
      ),
    ])
  }
  let mistake = match share.mistake {
    Some(("fixed-password" | "fixed-password-again", why)) => why
    _ => ""
  }
  @html.form(
    class="fields box",
    on_submit=on_submit(emit, () => {
      Share(
        Chosen(
          password=field("fixed-password"),
          again=field("fixed-password-again"),
        ),
      )
    }),
    attrs=Attrs::build().novalidate(true),
    [
      password_field(
        "fixed-password", "Fixed password", "fixed-hint fixed-error",
      ),
      p(
        id="fixed-hint",
        class="hint",
        "At least 8 characters, with a capital letter, a small letter and a digit. It is not kept, only something to check it with.",
      ),
      password_field("fixed-password-again", "Once more", "fixed-error"),
      p(
        id="fixed-error",
        class="error",
        attrs=Attrs::build().role("alert"),
        mistake,
      ),
      div(class="actions", [
        button(
          id="cancel-password",
          type_="button",
          on_click=tell(ChooseCancelled),
          "Cancel",
        ),
        button(
          id="save-password",
          class="primary",
          type_="submit",
          disabled=!model.linked,
          "Save",
        ),
      ]),
    ],
  )
}

///|
/// Leads from the form to connect to the page to share.
fn share_entry(model : Model, emit : @rabbita.Emit[Msg]) -> Html {
  let on = model.share.is_on()
  div(class="share-entry", [
    p(
      class="hint",
      if on {
        "This Mac is shared."
      } else {
        "Let others see and control this Mac."
      },
    ),
    button(
      id="share-open",
      type_="button",
      on_click=emit(Share(Opened)),
      if on {
        "Sharing…"
      } else {
        "Share this Mac…"
      },
    ),
  ])
}

///|
/// Stays on top of everything while someone is connected.
fn sign(model : Model, text : String, emit : @rabbita.Emit[Msg]) -> Html {
  let show = model.status is Idle(_) && !model.share.shown
  div(id="sign", [
    p(attrs=Attrs::build().role("status"), text),
    if show {
      button(
        id="sign-show",
        type_="button",
        on_click=emit(Share(Opened)),
        "Show",
      )
    } else {
      @html.nothing
    },
    button(
      id="stop-sharing",
      type_="button",
      disabled=!model.linked,
      on_click=emit(Share(StopPressed)),
      "Stop sharing",
    ),
  ])
}

///|
/// Someone wants in without a password. It lies over everything.
fn question(
  model : Model,
  viewer : @link.Viewer,
  emit : @rabbita.Emit[Msg],
) -> Html {
  let share = model.share
  let others = share.now.asking.length() - 1
  let line = (id, title : String, value : String) => {
    div(class="credential", [
      span(class="hint", title),
      @html.strong(id~, value),
    ])
  }
  // It takes the focus rather than a button, and Tab comes to "Refuse" first:
  // no key typed for something else lets anybody in.
  div(
    id="asking",
    class="card",
    attrs=Attrs::build()
      .role("alertdialog")
      .aria_labelledby("asking-title")
      .aria_describedby("asking-text")
      .tabindex(-1),
    [
      @html.h1(id="asking-title", share.asks(viewer)),
      div(id="asking-text", class="fields", [
        div(class="box", [
          line("asking-name", "Name", viewer.name),
          line("asking-id", "ID", @logic.group_id(viewer.id)),
          line("asking-address", "Address", viewer.address),
        ]),
        if viewer.wrong_password {
          p(
            id="asking-wrong",
            class="warning",
            "It tried a wrong password first.",
          )
        } else {
          @html.nothing
        },
        p(
          class="hint",
          "Anyone can give any name and ID. Accept only if you know who this is and expect it.",
        ),
        if others > 0 {
          p(
            id="asking-others",
            class="hint",
            if others == 1 {
              "One more is waiting."
            } else {
              "\{others} more are waiting."
            },
          )
        } else {
          @html.nothing
        },
      ]),
      div(class="actions even", [
        button(
          id="refuse",
          type_="button",
          disabled=!model.linked,
          on_click=emit(Share(RefusePressed(viewer.number))),
          "Refuse",
        ),
        button(
          id="accept",
          type_="button",
          disabled=!model.linked || !share.armed,
          on_click=emit(Share(AcceptPressed(viewer.number))),
          "Accept",
        ),
      ]),
    ],
  )
}
