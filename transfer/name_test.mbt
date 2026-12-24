///|
fn split(
  name : String,
  peer~ : @transfer.System = Unix,
  here~ : @transfer.System = Unix,
) -> Array[String]? {
  Some(@transfer.split_name(name, peer~, here~)) catch {
    _ => None
  }
}

///|
test "good names" {
  assert_eq(split("a.txt"), Some(["a.txt"]))
  assert_eq(
    split("safe/.hidden/file ..x"),
    Some(["safe", ".hidden", "file ..x"]),
  )
  assert_eq(split("dir\\sub/f", peer=Windows), Some(["dir", "sub", "f"]))
  assert_eq(
    split("über/文件.txt", here=Windows),
    Some(["über", "文件.txt"]),
  )
  // Legal between Unix systems.
  assert_eq(split("report:notes"), Some(["report:notes"]))
  assert_eq(split("con"), Some(["con"]))
  assert_eq(split("..."), Some(["..."]))
  assert_eq(split("console.log", here=Windows), Some(["console.log"]))
}

///|
test "names that would leave the folder" {
  let systems : Array[@transfer.System] = [Unix, Windows]
  for peer in systems {
    for here in systems {
      for
        name in [
          "", ".", "..", "../x", "a/../b", "a/..", "/etc/passwd", "//x", "a//b",
          "a/", "./a", "a/./b", "a\u{0}b", "\u{0}", "\\\\server\\share\\x", "\\x",
          "..\\x", "a\\..\\..\\x",
        ] {
        if split(name, peer~, here~) is Some(parts) {
          fail("\{name.escape()} became \{parts.join(" | ")}")
        }
      }
    }
  }
  // The peer has no such separator, so this is not a folder there.
  assert_eq(split("a\\b"), None)
  assert_eq(split("a\\b", here=Windows), None)
}

///|
test "names that Windows takes for something else" {
  for
    name in [
      "C:", "C:x", "C:\\x", "C:/x", "c:/windows/x", "file:stream", "file::$DATA",
      "a/f:s:$DATA", "CON", "con", "aux.txt", "a/NUL", "nul .txt", "COM1", "com9.log",
      "LPT1", "COM¹", "CONIN$", "f.", "f ", ".. /x", "a/... /x", "f?", "f*", "a<b",
      "a>b", "a\"b", "a|b", "a\nb",
    ] {
    assert_eq(split(name, here=Windows), None)
    assert_eq(split(name, peer=Windows), None)
  }
}

///|
test "deep folders" {
  assert_true(split(Array::make(256, "a").join("/")) is Some(_))
  assert_eq(split(Array::make(257, "a").join("/")), None)
}

///|
test "the name of a download" {
  fn last(path, peer) {
    Some(@transfer.last_name(path, peer~, here=Unix)) catch {
      _ => None
    }
  }

  assert_eq(last("/data/a.txt", Unix), Some("a.txt"))
  assert_eq(last("/data/dir/", Unix), Some("dir"))
  assert_eq(last("C:\\data\\a.txt", Windows), Some("a.txt"))
  assert_eq(last("C:/data\\dir\\", Windows), Some("dir"))
  for path in ["", "/", "/data/..", "/data/."] {
    assert_eq(last(path, Unix), None)
  }
  for path in ["C:\\", "C:", "C:\\a\\..", "C:\\a\\b:c"] {
    assert_eq(last(path, Windows), None)
  }
}

///|
test "joining" {
  assert_eq(@transfer.join_path("/a", "b/c", system=Unix), "/a/b/c")
  assert_eq(@transfer.join_path("/", "b", system=Unix), "/b")
  assert_eq(@transfer.join_path("C:\\", "b/c", system=Windows), "C:\\b\\c")
  assert_eq(@transfer.join_path("C:\\a", "b", system=Windows), "C:\\a\\b")
  assert_eq(@transfer.join_path("/a", "", system=Unix), "/a")
}

///|
test "names of unfinished files" {
  let name = @transfer.partial_name("a.txt", size=5, modified=6)
  assert_eq(name.length(), "a.txt".length() + 1 + 16 + 5)
  assert_true(name.has_prefix("a.txt.") && name.has_suffix(".part"))
  assert_true(name != @transfer.partial_name("a.txt", size=6, modified=6))
  assert_true(name != @transfer.partial_name("a.txt", size=5, modified=7))
  // A peer cannot name a file like that.
  assert_eq(split(name), None)
  assert_eq(split(name.to_upper()), None)
  assert_eq(split("a.txt.part"), Some(["a.txt.part"]))
  // Long names leave room, also in UTF-8.
  let long = @transfer.partial_name("文".repeat(85), size=5, modified=6)
  assert_true(@utf8.encode(long).length() <= 255)
  assert_true(
    long != @transfer.partial_name("文".repeat(84), size=5, modified=6),
  )
}

///|
test "the folder above" {
  let unix = path => @transfer.parent_path(path, system=Unix)
  assert_eq(unix("/home/ann/"), Some("/home"))
  assert_eq(unix("/home"), Some("/"))
  assert_eq(unix("/a\\b/c"), Some("/a\\b"))
  assert_eq(unix("/"), None)
  assert_eq(unix(""), None)
  let windows = path => @transfer.parent_path(path, system=Windows)
  assert_eq(windows("C:\\Users\\Ann"), Some("C:\\Users"))
  assert_eq(windows("C:\\Users/Ann"), Some("C:\\Users"))
  assert_eq(windows("C:\\Users"), Some("C:\\"))
  assert_eq(windows("C:\\"), Some("/"))
  assert_eq(windows("/"), None)
}
