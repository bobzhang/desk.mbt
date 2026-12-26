///|
/// Bytes that do not compress.
fn noise(length : Int32) -> Bytes {
  let mut state = 7U
  Bytes::makei(length, _ => {
    state = state * 1664525 + 1013904223
    (state >> 24).to_byte()
  })
}

///|
/// Files on both sides, in the folders `here` and `there`.
async fn make_files(here : String, there : String) -> Unit {
  let put = async fn(path : String, data : Bytes) {
    @fs.write_binary(path, data, create_mode=CreateOrTruncate)
  }
  for folder in ["\{there}/Photos/桌面", "\{there}/Many", "\{here}/Music"] {
    @fs.mkdir(folder, recursive=true)
  }
  put("\{there}/Photos/桌面/sea.jpg", noise(3_000_000))
  put("\{there}/Photos/notes.txt", b"by the sea")
  put("\{there}/.profile", b"")
  put("\{there}/report.pdf", noise(400_000))
  put("\{here}/draft.txt", b"a first draft")
  put("\{here}/video.mp4", noise(5_000_000))
  for i in 0..<10_000 {
    put("\{there}/Many/file \{i + 10_000}.txt", b"")
  }
}

///|
/// The number of the row that shows this name.
async fn Window::row(self : Window, side : String, name : String) -> String {
  let row = "[...document.querySelectorAll('#files-\{side} .row')].find(row => row.querySelector('.name').textContent === '\{name}')"
  self.wait("a row for \{name}", "!!\{row}")
  self.text("\{row}.id")
}

///|
async fn Window::transfer_ends(
  self : Window,
  id : Int32,
  text : String,
) -> Unit {
  self.wait(
    "“\{text}”",
    "document.getElementById('transfer-\{id}-text')?.textContent === '\{text}'",
  )
}

///|
/// Files through the panel, while the session goes on.
async fn drive_files(
  window : Window,
  machine : Machine,
  here : String,
  there : String,
) -> Unit {
  let same : async (String, String) -> Unit = (a, b) => {
    assert_true(@fs.read_binary(a) == @fs.read_binary(b))
  }
  check("a folder and a file come here", () => {
    window.click("files-button")
    let photos = window.row("there", "Photos")
    window.wait(
      "the keyboard in the list", "document.activeElement?.id === 'files-there'",
    )
    assert_eq(
      window.text("document.getElementById('files-there-path').value"),
      there,
    )
    window.click(photos)
    window.picture("9-files")
    window.click("files-there-copy")
    window.transfer_ends(1, "Done: 2 files")
    same("\{here}/Photos/桌面/sea.jpg", "\{there}/Photos/桌面/sea.jpg")
    same("\{here}/Photos/notes.txt", "\{there}/Photos/notes.txt")
    // It shows up by itself.
    window.row("here", "Photos") |> ignore
  })
  check("a file goes there, and again only after a question", () => {
    window.click(window.row("here", "draft.txt"))
    window.click("files-here-copy")
    window.transfer_ends(2, "Done: 1 file")
    same("\{here}/draft.txt", "\{there}/draft.txt")
    @fs.write_binary(
      "\{here}/draft.txt",
      b"a second one",
      create_mode=CreateOrTruncate,
    )
    window.click(window.row("here", "draft.txt"))
    window.click("files-here-copy")
    window.shows("transfer-3-overwrite")
    window.picture("10-question")
    window.send("Emulation.setEmulatedMedia", {
      "features": [{ "name": "prefers-color-scheme", "value": "dark" }],
    })
    window.picture("11-question-dark")
    window.send("Emulation.setEmulatedMedia", { "features": [] })
    window.send("Emulation.setDeviceMetricsOverride", {
      "width": 700,
      "height": 480,
      "deviceScaleFactor": 1,
      "mobile": false,
    })
    window.shows("transfer-3-overwrite")
    window.picture("13-small-window")
    window.send("Emulation.clearDeviceMetricsOverride", {})
    window.click("transfer-3-overwrite")
    window.transfer_ends(3, "Done: 1 file")
    same("\{here}/draft.txt", "\{there}/draft.txt")
  })
  check("keys in the panel stay here", () => {
    window.click(window.row("there", "Many"))
    window.key("Enter", "Enter", 13)
    window.row("there", "file 10000.txt") |> ignore
    let started = window.number("performance.now()")
    window.key("End", "End", 35)
    window.row("there", "file 19999.txt") |> ignore
    println(
      "  to the end of 10000 files in \{(window.number("performance.now()") - started).to_int()} ms, \{window.text("document.querySelectorAll('#files-there .row').length")} rows drawn",
    )
    window.picture("12-long-list")
    window.key("Backspace", "Backspace", 8)
    window.row("there", "Photos") |> ignore
    window.click("files-there-new")
    window.fill("files-name", "New here")
    window.click("files-create")
    window.row("there", "New here") |> ignore
    assert_true(@fs.kind("\{there}/New here") is Directory)
    window.click("files-hidden")
    window.row("there", ".profile") |> ignore
    window.click("files-button")
    window.wait("no panel", "!document.getElementById('files')")
    window.key("KeyB", "b", 66)
    let first = machine.expect("a key", union => {
      if union is KeyEvent({ union: Chr(code), down: true, .. }) {
        Some(code)
      } else {
        None
      }
    })
    assert_eq(first, 56)
  })
}

///|
/// A new folder, another name for it, and removing it, on both sides. What goes
/// from here lands in the folder `trash`.
async fn drive_removing(
  window : Window,
  files : (String, String, String),
) -> Unit {
  let (here, there, trash) = files
  let question = "document.getElementById('files-remove')"
  check("a folder is made and gets another name, on both sides", () => {
    window.click("files-button")
    for side in [("here", here), ("there", there)] {
      let (side, folder) = side
      window.click("files-\{side}-new")
      window.fill("files-name", "First name")
      window.click("files-create")
      window.click(window.row(side, "First name"))
      window.click("files-\{side}-rename")
      window.wait(
        "the old name in the field", "document.activeElement?.id === 'files-name' && document.activeElement.value === 'First name'",
      )
      window.fill("files-name", "Second name")
      window.type_key("Enter", "\r", 13)
      window.row(side, "Second name") |> ignore
      assert_true(@fs.kind("\{folder}/Second name") is Directory)
      assert_false(@fs.exists("\{folder}/First name"))
    }
  })
  check("removing it needs more than Return, on both sides", () => {
    // Links lead out of it, and must not be followed.
    let outside = "\{here}/Music/outside"
    @fs.mkdir(outside)
    let put = async fn(path : String) {
      @fs.write_binary(path, b"keep me", create_mode=CreateOrTruncate)
    }
    put("\{outside}/precious")
    for side in [("here", here), ("there", there)] {
      let (side, folder) = side
      let doomed = "\{folder}/Second name"
      @fs.mkdir("\{doomed}/below")
      put("\{doomed}/below/a.txt")
      put("\{doomed}/b.txt")
      @fs.symlink(target=outside, "\{doomed}/way out")
      let ask = async fn() {
        window.wait(
          "the easy answer", "document.activeElement?.id === 'files-keep'",
        )
        window.says("files-removal", "“Second name” with 2 files in it")
      }
      window.click(window.row(side, "Second name"))
      window.click("files-\{side}-remove")
      ask()
      window.picture("14-remove-\{side}")
      window.type_key("Enter", "\r", 13)
      window.wait("no question", "!\{question}")
      // Command and Backspace.
      window.key("Backspace", "Backspace", 8, modifiers=4)
      ask()
      window.key("Escape", "Escape", 27)
      window.wait("no question", "!\{question}")
      assert_true(@fs.exists("\{doomed}/below/a.txt"))
      window.click("files-\{side}-remove")
      ask()
      window.click("files-remove")
      window.wait(
        "the folder gone from the list",
        "![...document.querySelectorAll('#files-\{side} .name')].some(name => name.textContent === 'Second name')",
      )
      window.wait(
        "nothing left to say", "!document.getElementById('files-removal')",
      )
      assert_false(@fs.exists(doomed))
      assert_true(@fs.exists("\{outside}/precious"))
    }
    // Only what was here can be put back.
    assert_eq(@fs.readdir(trash, include_hidden=true), ["Second name"])
    assert_true(@fs.exists("\{trash}/Second name/below/a.txt"))
    window.click("files-button")
    window.wait("no panel", "!document.getElementById('files')")
  })
}
