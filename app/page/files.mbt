///|
/// The height of a row in the lists, as in page.css.
const ROW_HEIGHT : Int32 = 24

///|
/// The panel for files, between the toolbar and the picture.
fn files_panel(model : Model, emit : @rabbita.Emit[Msg]) -> Html {
  let files = model.files
  let tell = (msg : @logic.FilesMsg) => emit(Files(msg))
  let (name, content) = match files.state {
    Ready => ("ready", files_ready(files, tell))
    Closed(error~) => ("closed", files_closed(error, tell))
    Connecting => ("connecting", files_progress("Connecting for files…", ""))
    LoggingIn => ("logging-in", files_progress("Logging in…", ""))
    WaitingForApproval =>
      (
        "approval",
        files_progress(
          "Waiting for approval", "Someone at the machine has to accept once more, for the files.",
        ),
      )
    NeedPassword(wrong~) => ("password", files_password(wrong, emit))
    NeedCode(wrong~) => ("code", files_code(wrong, emit))
  }
  @html.section(
    id="files",
    attrs=Attrs::build().aria_label("Files").tabindex(-1),
    Map([(name, content), ("transfers", files_transfers(files, tell))]),
  )
}

///|
fn files_progress(title : String, text : String) -> Html {
  div(class="files-message", attrs=Attrs::build().role("status"), [
    div(class="progress", [
      span(class="spinner", attrs=Attrs::build().aria_hidden("true"), ""),
      @html.strong(title),
    ]),
    p(text),
  ])
}

///|
fn files_closed(
  error : String,
  tell : (@logic.FilesMsg) -> @rabbita.Cmd,
) -> Html {
  div(class="files-message", [
    p(
      class="error",
      attrs=Attrs::build().role("alert"),
      if error == "" {
        "The connection for files has ended."
      } else {
        error
      },
    ),
    button(
      id="files-again",
      type_="button",
      on_click=tell(Again),
      "Connect again",
    ),
  ])
}

///|
fn files_password(wrong : Bool, emit : @rabbita.Emit[Msg]) -> Html {
  @html.form(
    class="files-message",
    on_submit=on_submit(emit, () => {
      Files(Login(password=field("files-password")))
    }),
    [
      p("The machine wants the password again for the files."),
      div(class="field", [
        label(for_="files-password", "Password"),
        @html.input(
          id="files-password",
          input_type=Password,
          auto_complete="off",
          attrs=Attrs::build()
            .aria_invalid(wrong.to_string())
            .aria_describedby("files-error"),
        ),
      ]),
      files_error(if wrong { "Wrong password. Try again." } else { "" }),
      div(class="actions", [
        button(
          id="files-ask",
          type_="button",
          on_click=emit(Files(Ask)),
          "Ask to accept",
        ),
        button(id="files-login", class="primary", type_="submit", "Log in"),
      ]),
    ],
  )
}

///|
fn files_code(wrong : Bool, emit : @rabbita.Emit[Msg]) -> Html {
  @html.form(
    class="files-message",
    on_submit=on_submit(emit, () => Files(Code(code=field("files-code")))),
    [
      p(
        "Enter the code from your authenticator app, or from the email just sent.",
      ),
      div(class="field", [
        label(for_="files-code", "Code"),
        @html.input(
          id="files-code",
          inputmode="numeric",
          auto_complete="one-time-code",
          attrs=Attrs::build()
            .aria_invalid(wrong.to_string())
            .aria_describedby("files-error"),
        ),
      ]),
      files_error(if wrong { "Wrong code. Try again." } else { "" }),
      div(class="actions", [
        button(
          id="files-submit-code",
          class="primary",
          type_="submit",
          "Continue",
        ),
      ]),
    ],
  )
}

///|
fn files_error(text : String) -> Html {
  p(id="files-error", class="error", attrs=Attrs::build().role("alert"), text)
}

///|
fn files_ready(
  files : @logic.Files,
  tell : (@logic.FilesMsg) -> @rabbita.Cmd,
) -> Html {
  div(class="sides", [
    files_side(files, Here, tell),
    files_side(files, There, tell),
  ])
}

///|
fn files_side(
  files : @logic.Files,
  side : @link.Side,
  tell : (@logic.FilesMsg) -> @rabbita.Cmd,
) -> Html {
  let pane = files.pane(side)
  let id = @logic.list_id(side)
  let title = match side {
    Here => "This computer"
    There => "The machine"
  }
  let small = (name, text : String, hint, disabled, msg) => {
    button(
      id="\{id}-\{name}",
      type_="button",
      title=hint,
      disabled~,
      on_click=tell(msg),
      attrs=Attrs::build().aria_label("\{hint}: \{title}"),
      text,
    )
  }
  let count = pane.picked()
  let copy = match side {
    Here => "Send"
    There => "Receive"
  }
  div(class="side", attrs=Attrs::build().role("group").aria_label(title), [
    div(class="side-head", [
      @html.h2(title),
      small("up", "↑", "Folder above", !pane.has_up, Show(side, Up)),
      small("home", "Home", "Home folder", false, Show(side, Home)),
      small("again", "↻", "Read again", pane.list == 0, Show(side, Again)),
      small(
        "new",
        "New folder",
        "New folder",
        pane.list == 0,
        Naming(Some(side)),
      ),
      button(
        id="\{id}-copy",
        class="primary",
        type_="button",
        disabled=count == 0,
        on_click=tell(CopyPressed(side)),
        if count == 0 {
          copy
        } else {
          "\{copy} \{count}"
        },
      ),
    ]),
    path_field(side, pane, title, tell),
    if files.naming == Some(side) {
      name_field(side, tell)
    } else {
      @html.nothing
    },
    p(class="error", attrs=Attrs::build().role("alert"), pane.trouble),
    files_list(side, pane, title, tell),
  ])
}

///|
fn path_field(
  side : @link.Side,
  pane : @logic.Pane,
  title : String,
  tell : (@logic.FilesMsg) -> @rabbita.Cmd,
) -> Html {
  let id = "\{@logic.list_id(side)}-path"
  @html.form(
    class="path",
    on_submit=@cmd.custom_cmd(scheduler => {
      scheduler.add(tell(Show(side, Path(field(id)))))
    }),
    Map([
      // Another folder, another field: what was typed into the old one is over.
      (
        pane.list.to_string(),
        @html.input(
          id~,
          value=pane.path,
          auto_complete="off",
          attrs=Attrs::build()
            .aria_label("Folder: \{title}")
            .attribute("spellcheck", "false")
            .attribute("autocapitalize", "off"),
        ),
      ),
    ]),
  )
}

///|
fn name_field(
  side : @link.Side,
  tell : (@logic.FilesMsg) -> @rabbita.Cmd,
) -> Html {
  @html.form(
    class="path",
    on_submit=@cmd.custom_cmd(scheduler => {
      scheduler.add(tell(Named(side, name=field("files-name"))))
    }),
    [
      @html.input(
        id="files-name",
        placeholder="Name of the new folder",
        auto_complete="off",
        attrs=Attrs::build()
          .aria_label("Name of the new folder")
          .attribute("spellcheck", "false")
          .on_keydown(event => {
            if event.key() == "Escape" {
              tell(Naming(None))
            } else {
              @cmd.none
            }
          }),
      ),
      button(id="files-create", type_="submit", "Create"),
      button(
        id="files-no-name",
        type_="button",
        on_click=tell(Naming(None)),
        "Cancel",
      ),
    ],
  )
}

///|
/// A list that draws only the rows around what is in sight.
fn files_list(
  side : @link.Side,
  pane : @logic.Pane,
  title : String,
  tell : (@logic.FilesMsg) -> @rabbita.Cmd,
) -> Html {
  let id = @logic.list_id(side)
  let (first, end) = pane.drawn()
  let rows : Map[String, Html] = Map([])
  for row in first..<end {
    rows[row.to_string()] = files_row(side, pane, row, tell)
  }
  let attrs = Attrs::build()
    .role("listbox")
    .tabindex(0)
    .aria_label("\{title}: \{pane.path}")
    .aria_multiselectable("true")
    .on_scroll(event => {
      let top = (scroll_top(event) / ROW_HEIGHT.to_double()).to_int()
      if top == pane.top {
        @cmd.none
      } else {
        tell(Scrolled(side, top~))
      }
    })
    .on_keydown(event => {
      guard @logic.list_key(
          event.key(),
          shift=event.shift_key(),
          command=event.meta_key() || event.ctrl_key(),
          page=rows_in_sight(event, ROW_HEIGHT),
        )
        is Some(key) else {
        return @cmd.none
      }
      event.prevent_default()
      tell(Moved(side, key))
    })
  if first <= pane.cursor && pane.cursor < end {
    attrs.aria_activedescendant("\{id}-\{pane.cursor}") |> ignore
  }
  div(id~, class="list", attrs~, [
    div(
      class="rows",
      style=["height: \{pane.count * ROW_HEIGHT}px"],
      attrs=Attrs::build().role("presentation"),
      rows,
    ),
    if pane.list > 0 && pane.count == 0 {
      p(class="empty", "This folder is empty.")
    } else {
      @html.nothing
    },
  ])
}

///|
fn files_row(
  side : @link.Side,
  pane : @logic.Pane,
  number : Int32,
  tell : (@logic.FilesMsg) -> @rabbita.Cmd,
) -> Html {
  let row = pane.row(number)
  let picked = pane.is_picked(number)
  let class = "row\{if number == pane.cursor { " at" } else { "" }}\{if row is Some({ folder: true, .. }) { " folder" } else { "" }}"
  let (name, size, date) = match row {
    Some({ name, folder, size, modified, }) =>
      (
        name,
        match size {
          Some(size) => @logic.size_text(size)
          None => if folder { "" } else { "Link" }
        },
        if modified > 0 {
          date_text(modified)
        } else {
          ""
        },
      )
    None => ("…", "", "")
  }
  let kind = if row is Some({ folder: true, .. }) { "folder" } else { size }
  let attrs = Attrs::build()
    .role("option")
    .aria_selected(picked.to_string())
    .aria_setsize(pane.count.to_string())
    .aria_posinset((number + 1).to_string())
    .aria_label([name, kind, date].filter(part => part != "").join(", "))
    .on_click(event => {
      let pick : @logic.Pick = if mouse_flag(event, "shiftKey") {
        Extend
      } else if mouse_flag(event, "metaKey") || mouse_flag(event, "ctrlKey") {
        Toggle
      } else {
        Only
      }
      tell(RowPressed(side, number, pick))
    })
    .on_dblclick(_ => tell(RowOpened(side, number)))
  div(
    id="\{@logic.list_id(side)}-\{number}",
    class~,
    style=["top: \{number * ROW_HEIGHT}px"],
    title=name,
    attrs~,
    [span(class="name", name), span(size), span(date)],
  )
}

///|
/// All transfers, the newest first.
fn files_transfers(
  files : @logic.Files,
  tell : (@logic.FilesMsg) -> @rabbita.Cmd,
) -> Html {
  let rows : Map[String, Html] = Map([])
  for transfer in files.transfers.rev() {
    rows[transfer.id.to_string()] = files_transfer(files, transfer, tell)
  }
  div(id="files-foot", [
    label(class="hidden-files", [
      @html.input(
        id="files-hidden",
        input_type=Checkbox,
        checked=files.hidden,
        on_change=@cmd.Emit(_ => tell(HiddenPressed)),
        attrs=Attrs::build().disabled(!files.is_ready()),
      ),
      @html.text("Show hidden files"),
    ]),
    div(
      id="files-transfers",
      attrs=Attrs::build().role("list").aria_label("Transfers").tabindex(-1),
      rows,
    ),
  ])
}

///|
fn files_transfer(
  files : @logic.Files,
  transfer : @link.Transfer,
  tell : (@logic.FilesMsg) -> @rabbita.Cmd,
) -> Html {
  let id = "transfer-\{transfer.id}"
  let name = @logic.transfer_name(transfer)
  let running = transfer.stage is (Waiting | Running)
  let act = (kind, text : String, msg, disabled) => {
    button(
      id="\{id}-\{kind}",
      type_="button",
      disabled~,
      on_click=tell(msg),
      attrs=Attrs::build().aria_label("\{text}: \{name}"),
      text,
    )
  }
  let parts : Array[Html] = [
    div(class="transfer-line", [
      span(
        class="name",
        title="To \{transfer.into}",
        if transfer.upload {
          "Sending \{name}"
        } else {
          "Receiving \{name}"
        },
      ),
      span(id="\{id}-text", class="hint", @logic.transfer_text(transfer)),
      if running {
        act("cancel", "Cancel", CancelPressed(transfer.id), !files.is_ready())
      } else {
        @html.nothing
      },
      if transfer.can_continue {
        let text = if transfer.stage is Interrupted {
          "Continue"
        } else {
          "Try again"
        }
        act("continue", text, ContinuePressed(transfer.id), !files.is_ready())
      } else {
        @html.nothing
      },
      if running {
        @html.nothing
      } else {
        act("forget", "Dismiss", ForgetPressed(transfer.id), false)
      },
    ]),
  ]
  if transfer.stage is Running {
    parts.push(progress_bar(transfer, name))
  }
  if transfer.question is Some(question) {
    parts.push(files_question(transfer, question, tell))
  }
  if transfer.problems.length() > 0 {
    let problems = transfer.problems.map(problem => @html.li(problem))
    if transfer.more_problems > 0 {
      problems.push(@html.li("and \{transfer.more_problems} more"))
    }
    parts.push(@html.ul(class="problems", problems))
  }
  div(id~, class="transfer", attrs=Attrs::build().role("listitem"), parts)
}

///|
fn progress_bar(transfer : @link.Transfer, name : String) -> Html {
  let attrs = Attrs::build().role("progressbar").aria_label(name)
  let width = match transfer.total {
    Some(total) => {
      let percent = @logic.percent(transfer.bytes, total)
      attrs
      .aria_valuemin("0")
      .aria_valuemax("100")
      .aria_valuenow(percent.to_string())
      |> ignore
      percent
    }
    None => 0
  }
  div(class="bar", attrs~, div(style=["width: \{width}%"], ""))
}

///|
fn files_question(
  transfer : @link.Transfer,
  question : @link.Question,
  tell : (@logic.FilesMsg) -> @rabbita.Cmd,
) -> Html {
  let answer = (kind, text : String, class, overwrite, all) => {
    button(
      id="transfer-\{transfer.id}-\{kind}",
      class~,
      type_="button",
      attrs=Attrs::build().on_click(event => {
        // The second press of a double click could meet the next question.
        if clicks(event) > 1 {
          @cmd.none
        } else {
          tell(Answered(transfer, question, overwrite~, all~))
        }
      }),
      text,
    )
  }
  let describe = (size, modified : Double) => {
    let size = @logic.size_text(size)
    if modified > 0 {
      "\{size}, \{date_text(modified)}"
    } else {
      size
    }
  }
  div(class="question", [
    p(attrs=Attrs::build().role("alert"), [
      @html.strong("“\{question.name}” is already there. "),
      @html.text(
        "Existing: \{describe(question.existing_size, question.existing_modified)}. New: \{describe(question.size, question.modified)}.",
      ),
    ]),
    div(class="actions", [
      answer("skip", "Skip", "", false, false),
      answer("overwrite", "Overwrite", "", true, false),
      answer("skip-all", "Skip all", "", false, true),
      answer("overwrite-all", "Overwrite all", "", true, true),
    ]),
  ])
}
