///|
let ours : @link.Nearby = {
  id: "192.168.1.7",
  hostname: "studio",
  username: "",
  platform: "Mac OS",
  address: "192.168.1.7",
  is_direct: true,
}

///|
let theirs : @link.Nearby = {
  id: "123456789",
  hostname: "",
  username: "ann",
  platform: "Linux",
  address: "192.168.1.8",
  is_direct: false,
}

///|
test "looking for machines happens only when asked, once at a time" {
  let (model, actions) = play(@logic.Model(), [linked, WayPicked(direct=true)])
  assert_false(actions.contains(Send(FindNearby)))
  assert_false(model.nearby.looked)
  let (model, actions) = play(model, [LookPressed, LookPressed])
  assert_eq(actions, [Send(FindNearby)])
  assert_true(model.nearby.looking)
  let (model, _) = play(model, [
    Received(Nearby(machines=[ours], looking=true)),
    Received(Nearby(machines=[ours, theirs], looking=false)),
  ])
  assert_eq(model.nearby.machines, [ours, theirs])
  let (model, actions) = play(model, [LookPressed])
  assert_eq(actions, [Send(FindNearby)])
  assert_true(model.nearby.machines.is_empty())
  let (model, _) = play(model, [Unlinked])
  assert_false(model.nearby.looking)
}

///|
test "picking a machine fills in the form and connects to nothing" {
  let (model, _) = play(@logic.Model(), [linked, WayPicked(direct=true)])
  let (picked, actions) = play(model, [NearbyPicked(theirs)])
  assert_eq(picked.address, "192.168.1.8")
  assert_eq(actions, [Focus("password")])
  let by_id = play(model, [WayPicked(direct=false)]).0
  let (picked, _) = play(by_id, [NearbyPicked(theirs)])
  assert_eq((picked.direct, picked.peer_id), (false, "123456789"))
  // No server knows this one.
  let (picked, _) = play(by_id, [NearbyPicked(ours)])
  assert_eq((picked.direct, picked.address), (true, "192.168.1.7"))
  assert_eq(picked.peer_id, "")
}

///|
test "how machines are shown" {
  let model = play(@logic.Model(), [linked, WayPicked(direct=true)]).0
  assert_eq(@logic.nearby_name(ours), "studio")
  assert_eq(model.nearby_details(ours), "Mac OS, 192.168.1.7")
  assert_eq(@logic.nearby_name(theirs), "123 456 789")
  assert_eq(
    model.nearby_details(theirs),
    "ann, Linux, ID 123 456 789, 192.168.1.8, may not allow connections by address",
  )
  assert_false(
    { ..model, direct: false, }.nearby_details(theirs).contains("may not"),
  )
}
