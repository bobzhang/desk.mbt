///|
pub extern "c" fn random(n : Int32) -> Bytes = "desk_random"

///|
#borrow(m, n, k)
pub extern "c" fn sodium_secretbox(m : Bytes, n : Bytes, k : Bytes) -> Bytes = "desk_secretbox"

///|
#borrow(m, n, pk, sk)
pub extern "c" fn sodium_box(
  m : Bytes,
  n : Bytes,
  pk : Bytes,
  sk : Bytes,
) -> Bytes = "desk_box"

///|
pub extern "c" fn sodium_box_keypair() -> Bytes = "desk_box_keypair"

///|
#borrow(m, k)
pub extern "c" fn sodium_generichash(m : Bytes, k : Bytes) -> Bytes = "desk_generichash"

///|
#borrow(m)
pub extern "c" fn sodium_sign(m : Bytes) -> Bytes = "desk_sign"
