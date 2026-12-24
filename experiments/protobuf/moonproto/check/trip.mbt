///|
/// Whether to compare JSON as well; off while timing.
let with_json : Ref[Bool] = Ref(true)

///|
fn[T : @reflect.Message] trip(msg : T, b : Bytes) -> (Bytes, String) raise {
  @proto.decode(b, msg)
  (@proto.encode(msg), if with_json.val { @pjson.encode(msg) } else { "" })
}
