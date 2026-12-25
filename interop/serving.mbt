///|
/// Serves files to one visitor of the oracle, as `host/service.mbt` would.
async fn serve_files(
  connection : @net.Connection,
  access : @hosting.Access,
  folder : String,
) -> Unit {
  defer connection.close()
  let host = @hosting.Host(
    @hosting.Config(
      machine=Machine(username="interop", hostname="here", platform="Mac OS"),
      displays=[Display(width=800, height=600)],
      address="203.0.113.9",
    ),
    access~,
    quality=QualityControl(now=@async.now()),
    now=@async.now(),
  )
  let wake = @async.Cond()
  // A mistake must not reach other files.
  let files = @serving.FileServer(
    host,
    on_output=() => wake.broadcast(),
    home=folder,
    root=folder,
  )
  @async.with_task_group(group => {
    let working = group.spawn(no_wait=true, () => files.run())
    group.spawn_bg(no_wait=true, () => {
      for ;; {
        let messages = host.take_outgoing()
        for message in messages {
          connection.send(message) catch {
            // The visitor left, which the loop below sees, too. This can come
            // together with the end of the group, and is no failure then.
            _ => return
          }
        }
        if messages.is_empty() {
          files.sent()
          wake.wait()
        }
      }
    })
    while !host.is_closed() {
      let message = connection.receive() catch {
        error if @async.is_being_cancelled() => raise error
        _ => None
      }
      guard message is Some(message) else { break }
      host.receive(message, now=@async.now()) |> ignore
      if host.is_logged_in() {
        connection.set_max_length(1 << 26)
      }
      files.update()
      wake.broadcast()
      files.wait_for_room()
    }
    host.lost() |> ignore
    files.update()
    working.wait()
    group.return_immediately()
  })
}

///|
/// We are the machine, and RustDesk's `fs.rs` copies files from and to it.
async fn visited_for_files(world : World) -> String {
  let (here, there) = world.sides("serving")
  let access = @hosting.Access(
    id="333333333",
    salt="pepper",
    permanent=@hosting.hash_password("files-password", salt="pepper"),
    approval=Password,
  )
  let states = []
  let changed = @async.Cond()
  let gone = @async.Queue(kind=Unbounded)
  let files = make_tree("\{here}/tree")
  let data = noise(4_000_000, 3)
  write("\{here}/large/a.txt", b"first")
  write("\{here}/large/b.bin", data)
  let resumed = []
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      @net.serve(
        server=world.server("registry"),
        server_key=server_key(),
        identity={
          id: "333333333",
          uuid: b"interop-machine",
          seed: signing_key(5).seed(),
        },
        on_status=status => {
          states.push(status)
          changed.broadcast()
        },
        (connection, _) => {
          let failure : Error? = try {
            serve_files(connection, access, there)
            None
          } catch {
            error => Some(error)
          }
          gone.put(failure)
        },
      )
    })
    while !states.contains(@net.Registration::Online) {
      changed.wait()
    }
    // Visits once and takes what the visitor says of each step.
    let visit : async (Array[String]) -> Array[String] = steps => {
      let folder = "\{there}/none"
      let task = [folder, ..steps].join(";")
      world.input.write(@utf8.encode("visit files files-password \{task}\n"))
      assert_eq(world.reports.visit(), "login 0 displays")
      // A folder that is not there means the user's own.
      let first = world.reports.visit()
      assert_true(first.has_prefix("folder \{there} "))
      let said = []
      for _ in steps {
        said.push(world.reports.visit())
      }
      if gone.get() is Some(error) {
        raise error
      }
      said
    }
    let blocks : (String, Int32) -> Int32 raise = (said, asked) => {
      guard said.split(" ").to_array() is ["copied", blocks, times] else {
        fail(said)
      }
      assert_eq(@string.parse_int(times), asked)
      @string.parse_int(blocks)
    }
    // Everything there and back.
    let said = visit([
      "up,\{here}/tree,\{there}/tree,ask",
      "create,\{there}/tree/hollow/inner",
      "down,\{there}/tree,\{here}/back,ask",
      "list,\{there}/tree/deep",
    ])
    blocks(said[0], 0) |> ignore
    assert_eq(said[1], "did")
    blocks(said[2], 0) |> ignore
    assert_eq(said[3], "folder \{there}/tree/deep .hidden,er")
    check_tree("\{there}/tree", files)
    check_same_time("\{here}/tree/big.log", "\{there}/tree/big.log")
    // RustDesk asks for empty folders separately.
    @fs.mkdir("\{here}/back/hollow/inner", recursive=true)
    check_tree("\{here}/back", files)
    // Cut in the middle, each way, and then on from there.
    for way in ["up", "down"] {
      let (from, to) = if way == "up" {
        ("\{here}/large", "\{there}/large")
      } else {
        ("\{there}/large", "\{here}/again")
      }
      assert_eq(visit(["\{way},\{from},\{to},cut"]), ["cut"])
      assert_false(@fs.exists("\{to}/b.bin"))
      // RustDesk sends files in the order the system lists them.
      let whole = @fs.exists("\{to}/a.txt")
      let said = visit(["\{way},\{from},\{to},resume"])
      // Both programs ask about what arrived whole.
      let count = blocks(said[0], if whole { 1 } else { 0 })
      assert_true(@fs.read_binary("\{to}/b.bin") == data)
      assert_eq(@fs.readdir(to, include_hidden=true).length(), 2)
      resumed.push(count)
    }
    // Files that are there already.
    for way in ["up", "down"] {
      let (mine, theirs) = ("\{here}/\{way}", "\{there}/\{way}")
      let (from, to) = if way == "up" { (mine, theirs) } else { (theirs, mine) }
      write("\{from}/a", b"new")
      write("\{from}/b", b"new")
      write("\{to}/a", b"other")
      blocks(visit(["\{way},\{from},\{to},keep"])[0], 1) |> ignore
      assert_eq(@fs.read_binary("\{to}/a"), b"other")
      assert_eq(@fs.read_binary("\{to}/b"), b"new")
      write("\{to}/b", b"another")
      blocks(visit(["\{way},\{from},\{to},replace"])[0], 2) |> ignore
      assert_eq(@fs.read_binary("\{to}/a"), b"new")
      assert_eq(@fs.read_binary("\{to}/b"), b"new")
    }
    let said = visit([
      "rename,\{there}/up/a,c",
      "rename,\{there}/up/c,b",
      "remove,\{there}/tree",
      "list,\{there}/tree",
      "create,\{here}/outside",
      "down,\{here}/large,\{here}/outside,ask",
    ])
    assert_eq(said[0], "did")
    assert_eq(said[1], "failed the name is taken")
    assert_eq(said[2], "did")
    assert_false(@fs.exists("\{there}/tree"))
    assert_eq(said[3], "failed no such file or folder")
    assert_eq(said[4], "failed Permission denied")
    assert_eq(said[5], "failed Permission denied")
    assert_false(@fs.exists("\{here}/outside"))
    world.input.write(@utf8.encode("visit files wrong /\n"))
    assert_eq(world.reports.visit(), "refused Wrong Password")
    group.return_immediately()
  })
  "both ways, \{resumed[0]} and \{resumed[1]} of 31 blocks after a cut, conflicts, and folders"
}
