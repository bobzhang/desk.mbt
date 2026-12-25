///|
using @html {type Html, type Attrs, div, p, button, label, span}

///|
fn view(model : Model, emit : @rabbita.Emit[Msg]) -> Html {
  // By name, so that a field keeps what is typed while something appears above
  // it.
  let parts : Map[String, Html] = Map([])
  if !model.linked {
    parts["unlinked"] = p(
      id="unlinked",
      class="notice",
      attrs=Attrs::build().role("status"),
      "Lost touch with the app. Trying again…",
    )
  }
  if model.share.sign() is Some(text) {
    parts["sign"] = sign(model, text, emit)
  }
  // One key for each kind of screen, or a field would keep what was typed into
  // the one it replaces.
  let (name, screen) = match model.status {
    Idle(_) if model.share.shown => ("share", share_page(model, emit))
    Idle(error~) =>
      (
        if model.direct {
          "connect-direct"
        } else {
          "connect"
        },
        connect_form(model, error, emit),
      )
    Connecting =>
      ("connecting", progress("Connecting to \{shown_id(model)}…", "", emit))
    // The toolbar stays, so that the picture does not jump.
    Reconnecting(..) =>
      (
        "toolbar",
        model.watched.map_or(@html.nothing, last => bar(model, last, emit)),
      )
    LoggingIn => ("logging-in", progress("Logging in…", "", emit))
    WaitingForApproval =>
      (
        "approval",
        progress(
          "Waiting for approval",
          "Someone at \{shown_id(model)} has to accept the connection.",
          emit,
        ),
      )
    NeedPassword(wrong~) => ("password", password_form(model, wrong, emit))
    NeedCode(wrong~) => ("code", code_form(wrong, emit))
    Watching(_) => ("toolbar", bar(model, model.status, emit))
  }
  if model.has_picture() {
    parts["bar"] = div(Map([(name, screen)]))
    parts["notices"] = notices(model, emit)
    if model.status is Reconnecting(error~, attempt~, seconds~) {
      parts["away"] = away(model, error, attempt, seconds, emit)
    }
    if model.files.shown {
      parts["files"] = files_panel(model, emit)
    }
  } else {
    parts["notices"] = notices(model, emit)
    parts["screen"] = div(class="screen", Map([(name, screen)]))
  }
  if model.share.now.asking.get(0) is Some(viewer) {
    parts["asking"] = question(model, viewer, emit)
  }
  div(id="page", parts)
}

///|
/// Machine IDs are read in groups of three.
fn shown_id(model : Model) -> String {
  if model.direct && model.address != "" {
    model.address
  } else if model.peer_id == "" {
    "the machine"
  } else {
    @logic.group_id(model.peer_id)
  }
}

///|
fn notices(model : Model, emit : @rabbita.Emit[Msg]) -> Html {
  div(
    id="notices",
    attrs=Attrs::build().role("status"),
    [
      for i, notice in model.notices => {
        div(class="notice", [
          p([
            if notice.title == "" {
              @html.nothing
            } else {
              @html.strong(notice.title)
            },
            span(notice.text),
          ]),
          button(
            type_="button",
            class="quiet",
            on_click=emit(NoticeDismissed(i)),
            "Dismiss",
          ),
        ])
      }
    ],
  )
}

///|
/// Always there, so that screen readers announce what appears in it.
fn error_line(text : String) -> Html {
  p(id="error", class="error", attrs=Attrs::build().role("alert"), text)
}

///|
/// Runs a message made when the form is submitted, not when it is drawn.
fn on_submit(emit : @rabbita.Emit[Msg], message : () -> Msg) -> @rabbita.Cmd {
  @cmd.custom_cmd(scheduler => scheduler.add(emit(message())))
}

///|
fn connect_form(
  model : Model,
  error : String,
  emit : @rabbita.Emit[Msg],
) -> Html {
  let text_field = (id, title, value, placeholder, typed : (String) -> Msg) => {
    let attrs = Attrs::build()
      .attribute("spellcheck", "false")
      .attribute("autocapitalize", "off")
    if model.mistake is Some((field, _)) && field == id {
      attrs.aria_invalid("true").aria_describedby("error") |> ignore
    }
    div(class="field", [
      label(for_=id, title),
      @html.input(
        id~,
        value~,
        placeholder~,
        auto_complete="off",
        on_input=@cmd.Emit(value => emit(typed(value))),
        attrs~,
      ),
    ])
  }
  let way = (id, direct, name : String) => {
    button(
      id~,
      type_="button",
      on_click=emit(WayPicked(direct~)),
      attrs=Attrs::build().aria_pressed((model.direct == direct).to_string()),
      name,
    )
  }
  let where_ = if model.direct {
    [
      text_field("address", "Address", model.address, "192.168.1.20", value => {
        AddressTyped(value)
      }),
      p(
        id="unencrypted",
        class="warning",
        "Not encrypted: anyone on the network in between can see the screen and everything you type. Use it only on a network you trust.",
      ),
    ]
  } else {
    [
      text_field("server", "Server", model.server, "rustdesk.example.com", value => {
        ServerTyped(value)
      }),
      text_field("key", "Server key", model.key, "The server's public key", value => {
        KeyTyped(value)
      }),
      text_field("peer-id", "Machine ID", model.peer_id, "123 456 789", value => {
        PeerTyped(value)
      }),
    ]
  }
  @html.form(
    class="card",
    on_submit=on_submit(emit, () => ConnectPressed(password=field("password"))),
    attrs=Attrs::build().novalidate(true),
    [
      @html.h1("Connect to a machine"),
      div(
        class="group way",
        attrs=Attrs::build().role("group").aria_label("How to connect"),
        [way("by-id", false, "By ID"), way("by-address", true, "By address")],
      ),
      ..where_,
      nearby(model, emit),
      div(class="field", [
        label(for_="password", [@html.text("Password "), span("optional")]),
        @html.input(
          id="password",
          input_type=Password,
          auto_complete="off",
          attrs=Attrs::build().aria_describedby("password-hint"),
        ),
        p(
          id="password-hint",
          class="hint",
          "Leave it empty to be asked, or to have someone at the machine accept.",
        ),
      ]),
      error_line(
        match model.mistake {
          Some((_, mistake)) => mistake
          None => error
        },
      ),
      div(class="actions", [
        button(
          id="connect",
          class="primary",
          type_="submit",
          disabled=!model.linked,
          if model.direct {
            "Connect without encryption"
          } else {
            "Connect"
          },
        ),
      ]),
      share_entry(model, emit),
    ],
  )
}

///|
fn password_form(
  model : Model,
  wrong : Bool,
  emit : @rabbita.Emit[Msg],
) -> Html {
  @html.form(
    class="card",
    on_submit=on_submit(emit, () => {
      LoginPressed(password=field("login-password"))
    }),
    [
      @html.h1("Password needed"),
      p(
        "Enter the password of \{shown_id(model)}, or ask someone there to accept.",
      ),
      div(class="field", [
        label(for_="login-password", "Password"),
        @html.input(
          id="login-password",
          input_type=Password,
          auto_complete="off",
          attrs=Attrs::build()
            .aria_invalid(wrong.to_string())
            .aria_describedby("error"),
        ),
      ]),
      error_line(if wrong { "Wrong password. Try again." } else { "" }),
      div(class="actions", [
        cancel(emit),
        button(
          id="ask",
          type_="button",
          disabled=!model.linked,
          on_click=emit(AskPressed),
          "Ask to accept",
        ),
        button(
          id="login",
          class="primary",
          type_="submit",
          disabled=!model.linked,
          "Log in",
        ),
      ]),
    ],
  )
}

///|
fn code_form(wrong : Bool, emit : @rabbita.Emit[Msg]) -> Html {
  @html.form(
    class="card",
    on_submit=on_submit(emit, () => CodePressed(code=field("code"))),
    [
      @html.h1("Code needed"),
      p(
        "Enter the code from your authenticator app, or from the email just sent.",
      ),
      div(class="field", [
        label(for_="code", "Code"),
        @html.input(
          id="code",
          inputmode="numeric",
          auto_complete="one-time-code",
          attrs=Attrs::build()
            .aria_invalid(wrong.to_string())
            .aria_describedby("error"),
        ),
      ]),
      error_line(if wrong { "Wrong code. Try again." } else { "" }),
      div(class="actions", [
        cancel(emit),
        button(id="submit-code", class="primary", type_="submit", "Continue"),
      ]),
    ],
  )
}

///|
fn progress(title : String, text : String, emit : @rabbita.Emit[Msg]) -> Html {
  // It takes the focus rather than the button, so that a second Enter does not
  // cancel.
  div(id="progress", class="card", attrs=Attrs::build().tabindex(-1), [
    div(class="progress", attrs=Attrs::build().role("status"), [
      span(class="spinner", attrs=Attrs::build().aria_hidden("true"), ""),
      @html.h1(title),
    ]),
    if text == "" {
      @html.nothing
    } else {
      p(text)
    },
    div(class="actions", [cancel(emit)]),
  ])
}

///|
fn cancel(emit : @rabbita.Emit[Msg]) -> Html {
  button(id="cancel", type_="button", on_click=emit(LeavePressed), "Cancel")
}

///|
/// Lies over the last picture while the connection is lost.
fn away(
  model : Model,
  error : String,
  attempt : Int32,
  seconds : Int32,
  emit : @rabbita.Emit[Msg],
) -> Html {
  // It takes the focus rather than a button: the user may be typing.
  div(id="away", class="card", attrs=Attrs::build().tabindex(-1), [
    div(class="progress", attrs=Attrs::build().role("status"), [
      span(class="spinner", attrs=Attrs::build().aria_hidden("true"), ""),
      div([@html.h1("Reconnecting…"), p(error)]),
    ]),
    // Not in the part above, or a screen reader would read every second.
    p(id="next-try", class="hint", @logic.next_try(attempt~, seconds~)),
    div(class="actions", [
      button(id="stop", type_="button", on_click=emit(LeavePressed), "Stop"),
      button(
        id="try-now",
        class="primary",
        type_="button",
        disabled=seconds == 0 || !model.linked,
        on_click=emit(TryNowPressed),
        "Try now",
      ),
    ]),
  ])
}

///|
/// The toolbar for what `status` says is being watched.
fn bar(model : Model, status : @link.Status, emit : @rabbita.Emit[Msg]) -> Html {
  guard status
    is Watching(
      hostname~,
      username~,
      platform~,
      screens~,
      current~,
      encrypted~,
      direct~,
      detour~,
    ) else {
    return @html.nothing
  }
  toolbar(
    model, hostname, username, platform, screens, current, encrypted, direct, detour,
    emit,
  )
}

///|
fn toolbar(
  model : Model,
  hostname : String,
  username : String,
  platform : String,
  screens : Array[@link.Screen],
  current : Int32,
  encrypted : Bool,
  direct : Bool,
  detour : String,
  emit : @rabbita.Emit[Msg],
) -> Html {
  let controls = model.controls()
  let parts : Array[Html] = [
    div(
      id="machine",
      title=@logic.describe_machine(hostname, username, platform),
      if hostname == "" {
        shown_id(model)
      } else {
        hostname
      },
    ),
  ]
  if !encrypted {
    parts.push(
      span(
        id="not-encrypted",
        title="Anyone on the network in between can see the screen and everything you type",
        "Not encrypted",
      ),
    )
  } else {
    parts.push(
      span(
        id="route",
        title=if direct {
          "Encrypted, and straight to the machine, without a relay"
        } else {
          "Encrypted, through the server's relay, which cannot read it. \{detour}"
        },
        if direct {
          "Direct"
        } else {
          "Relayed"
        },
      ),
    )
  }
  if screens.length() > 1 {
    parts.push(
      div(
        class="group",
        attrs=Attrs::build().role("group").aria_label("Displays"),
        [
          for i, screen in screens => {
            let name = "Display \{i + 1}: \{screen.width} × \{screen.height}"
            button(
              id="display-\{i}",
              type_="button",
              title=name,
              on_click=emit(DisplayPicked(i)),
              attrs=Attrs::build()
                .aria_label(name)
                .aria_pressed((i == current).to_string()),
              (i + 1).to_string(),
            )
          }
        ],
      ),
    )
  }
  let quality = (value, name : String) => {
    @html.option(value~, selected=model.quality == value, name)
  }
  parts.push(
    @html.select(
      id="quality",
      title="Picture quality",
      on_change=@cmd.Emit(value => emit(QualityPicked(value))),
      attrs=Attrs::build().aria_label("Picture quality"),
      [
        quality("best", "Best picture"),
        quality("balanced", "Balanced"),
        quality("low", "Fastest"),
      ],
    ),
  )
  parts.push(
    if model.can_control {
      button(
        id="view-only",
        type_="button",
        title="Watch without sending mouse and keyboard",
        on_click=emit(ViewOnlyPressed),
        attrs=Attrs::build().aria_pressed(model.view_only.to_string()),
        "View only",
      )
    } else {
      span(
        id="no-control",
        title="The machine does not accept mouse and keyboard",
        "View only",
      )
    },
  )
  parts.push(
    button(
      id="sound",
      type_="button",
      title=if model.can_hear {
        "Play the machine's sound here"
      } else {
        "The machine does not share its sound"
      },
      disabled=!model.can_hear,
      on_click=emit(SoundPressed),
      attrs=Attrs::build().aria_pressed(model.hears().to_string()),
      "Sound",
    ),
  )
  if model.may_share_clipboard {
    parts.push(
      button(
        id="share-clipboard",
        type_="button",
        title="What is copied on one side can be pasted on the other",
        // Nothing is shared while only watching.
        disabled=model.view_only,
        on_click=emit(ShareClipboardPressed),
        attrs=Attrs::build().aria_pressed(model.share_clipboard.to_string()),
        "Share clipboard",
      ),
    )
  }
  parts.push(
    button(
      id="files-button",
      type_="button",
      title=if model.files.allowed {
        "Copy files from and to the machine"
      } else {
        "The machine does not allow transferring files"
      },
      disabled=!model.is_watching() ||
        (!model.files.allowed && !model.files.shown),
      on_click=emit(Files(Pressed)),
      attrs=Attrs::build().aria_expanded(model.files.shown.to_string()),
      model.files.label(),
    ),
  )
  if @logic.has_ctrl_alt_del(platform) {
    parts.push(
      button(
        id="ctrl-alt-del",
        type_="button",
        disabled=!controls,
        on_click=emit(CtrlAltDelPressed),
        "Ctrl+Alt+Del",
      ),
    )
  }
  if @logic.has_lock(platform) {
    parts.push(
      button(
        id="lock",
        type_="button",
        title="Lock the machine's screen",
        disabled=!controls,
        on_click=emit(LockPressed),
        "Lock",
      ),
    )
  }
  parts.push(
    span(
      id="delay",
      title="Round trip to the machine. Video: \{model.bitrate} kbit/s",
      match model.delay {
        Some(delay) => "\{delay} ms"
        None => ""
      },
    ),
  )
  parts.push(
    button(
      id="full-screen",
      type_="button",
      on_click=emit(FullScreenPressed),
      attrs=Attrs::build().aria_pressed(model.full_screen.to_string()),
      if model.full_screen {
        "Leave full screen"
      } else {
        "Full screen"
      },
    ),
  )
  parts.push(
    button(
      id="disconnect",
      type_="button",
      on_click=emit(LeavePressed),
      "Disconnect",
    ),
  )
  div(
    id="toolbar",
    attrs=Attrs::build().role("toolbar").aria_label("Session"),
    parts,
  )
}
