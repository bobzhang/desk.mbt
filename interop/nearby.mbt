///|
/// Both ways, with RustDesk's code from its `lan.rs` on the other side. All of it
/// stays on this machine.
async fn nearby(world : World) -> String {
  let found = []
  @net.find_nearby(lasting=1000, at=[world.server("nearby")], machine => {
    found.push(machine)
  })
  guard found is [machine] else { fail("found \{found.length()} machines") }
  assert_eq(machine, {
    id: PEER_ID,
    hostname: "oracle",
    username: "tester",
    platform: "Linux",
    address: "127.0.0.1",
    is_direct: false,
  })
  assert_eq(search_as_rustdesk(world, "123456780"), "123456780")
  // RustDesk connects without a server to an ID that is an address.
  let id = search_as_rustdesk(world, "")
  guard id.strip_prefix("127.0.0.1:") is Some(_) else { fail(id) }
  "RustDesk's code answers us and finds us, once each, with and without an ID"
}

///|
/// The ID under which RustDesk's code finds a machine of ours.
async fn search_as_rustdesk(world : World, id : String) -> String {
  let ready : @async.Queue[UInt16] = @async.Queue(kind=Unbounded)
  let mut found = ""
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      @net.serve_direct(
        port=0,
        only_here=true,
        announce=@net.Announcement(
          id~,
          hostname="mac",
          platform="Mac OS",
          port=0,
        ),
        on_announced=port => ignore(ready.try_put(port)) catch { _ => () },
        (_, _) => (),
      )
    })
    world.input.write(@utf8.encode("visit nearby \{ready.get()}\n"))
    let line = world.reports.visit()
    guard line.split(" ").to_array()
      is ["nearby", id, "mac", "Mac_OS", "127.0.0.1"] else {
      fail(line)
    }
    found = id.to_owned()
    assert_eq(world.reports.visit(), "nearby-done")
    group.return_immediately()
  })
  found
}
