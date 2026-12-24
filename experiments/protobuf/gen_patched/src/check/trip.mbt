///|
/// Whether to compare JSON as well; off while timing.
let with_json : Ref[Bool] = Ref(true)

///|
fn[T : @lib.Write + ToJson] trip(msg : T, _ : Bytes) -> (Bytes, String) raise {
  let out = @buffer.Buffer()
  @lib.Write::write(msg, out as &@lib.Writer)
  (out.to_bytes(), if with_json.val { msg.to_json().stringify() } else { "" })
}
