#include <moonbit.h>
#include <stdint.h>
#include <string.h>

// Declared here so the build needs no include path; signatures match sodium.h.
int sodium_init(void);
void randombytes_buf(void *, size_t);
int crypto_secretbox_easy(unsigned char *, const unsigned char *, unsigned long long, const unsigned char *, const unsigned char *);
int crypto_box_easy(unsigned char *, const unsigned char *, unsigned long long, const unsigned char *, const unsigned char *, const unsigned char *);
int crypto_box_keypair(unsigned char *, unsigned char *);
int crypto_generichash(unsigned char *, size_t, const unsigned char *, unsigned long long, const unsigned char *, size_t);
int crypto_sign_keypair(unsigned char *, unsigned char *);
int crypto_sign(unsigned char *, unsigned long long *, const unsigned char *, unsigned long long, const unsigned char *);

MOONBIT_FFI_EXPORT moonbit_bytes_t desk_random(int32_t n) {
  moonbit_bytes_t out = moonbit_make_bytes(n, 0);
  if (sodium_init() >= 0) randombytes_buf(out, (size_t)n);
  return out;
}

MOONBIT_FFI_EXPORT moonbit_bytes_t desk_secretbox(moonbit_bytes_t m, moonbit_bytes_t n, moonbit_bytes_t k) {
  int32_t len = Moonbit_array_length(m);
  moonbit_bytes_t out = moonbit_make_bytes(len + 16, 0);
  crypto_secretbox_easy(out, m, len, n, k);
  return out;
}

MOONBIT_FFI_EXPORT moonbit_bytes_t desk_box(moonbit_bytes_t m, moonbit_bytes_t n, moonbit_bytes_t pk, moonbit_bytes_t sk) {
  int32_t len = Moonbit_array_length(m);
  moonbit_bytes_t out = moonbit_make_bytes(len + 16, 0);
  crypto_box_easy(out, m, len, n, pk, sk);
  return out;
}

// Public key then secret key.
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_box_keypair(void) {
  moonbit_bytes_t out = moonbit_make_bytes(64, 0);
  crypto_box_keypair(out, out + 32);
  return out;
}

MOONBIT_FFI_EXPORT moonbit_bytes_t desk_generichash(moonbit_bytes_t m, moonbit_bytes_t k) {
  moonbit_bytes_t out = moonbit_make_bytes(32, 0);
  crypto_generichash(out, 32, m, Moonbit_array_length(m), k, Moonbit_array_length(k));
  return out;
}

// Public key (32), secret key (64), then the signature followed by the message.
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_sign(moonbit_bytes_t m) {
  int32_t len = Moonbit_array_length(m);
  moonbit_bytes_t out = moonbit_make_bytes(96 + 64 + len, 0);
  crypto_sign_keypair(out, out + 32);
  unsigned long long n;
  crypto_sign(out + 96, &n, m, len, out + 32);
  return out;
}
