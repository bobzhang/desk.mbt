///|
fn hex(b : Bytes) -> String {
  let sb = StringBuilder()
  for x in b {
    sb.write_string(x.to_hex())
  }
  sb.to_string()
}

///|
fn main {
  let key = Bytes::makei(32, i => (i * 7 + 1).to_byte())
  let nonce = Bytes::makei(24, i => (i * 5 + 3).to_byte())
  let msg = Bytes::makei(150, i => (i * 3).to_byte())
  println(hex(@oracle.sodium_secretbox(msg, nonce, key)))
  println(hex(@oracle.sodium_generichash(msg, key)))
}
