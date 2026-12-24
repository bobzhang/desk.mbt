// Writes screen0.vp9 and screen1.vp9, the test machine's two displays: four coloured
// quarters and a black bar that moves 16 pixels to the right in each of 60 frames.
// Each frame is its length (LE32), 1 for a key frame, then the VP9 data.
//
//   cc make_clips.c -I/opt/homebrew/include -L/opt/homebrew/lib -lvpx -o /tmp/make_clips && /tmp/make_clips
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vpx/vp8cx.h>
#include <vpx/vpx_encoder.h>

// Y, U, V in BT.601: red, green, blue, white; then yellow, cyan, magenta, grey.
static const unsigned char COLOURS[2][4][3] = {
    {{81, 90, 240}, {145, 54, 34}, {41, 240, 110}, {235, 128, 128}},
    {{210, 16, 146}, {170, 166, 16}, {106, 202, 222}, {126, 128, 128}},
};

static void fill(vpx_image_t *img, int screen, int n) {
  for (int plane = 0; plane < 3; plane++) {
    int shift = plane ? 1 : 0, w = img->d_w >> shift, h = img->d_h >> shift;
    for (int y = 0; y < h; y++)
      for (int x = 0; x < w; x++) {
        int bar = (x << shift) / 16 == n, quarter = (y >= h / 2) * 2 + (x >= w / 2);
        unsigned char v = bar ? (plane ? 128 : 16) : COLOURS[screen][quarter][plane];
        img->planes[plane][y * img->stride[plane] + x] = v;
      }
  }
}

static void clip(const char *path, int screen, int w, int h) {
  vpx_codec_enc_cfg_t c;
  vpx_codec_ctx_t ctx;
  vpx_codec_enc_config_default(vpx_codec_vp9_cx(), &c, 0);
  c.g_w = w;
  c.g_h = h;
  c.g_timebase.num = 1;
  c.g_timebase.den = 30;
  c.g_lag_in_frames = 0;
  c.kf_mode = VPX_KF_DISABLED;
  c.rc_target_bitrate = 1000;
  if (vpx_codec_enc_init(&ctx, vpx_codec_vp9_cx(), &c, 0)) exit(1);
  vpx_codec_control(&ctx, VP8E_SET_CPUUSED, 5);
  vpx_image_t *img = vpx_img_alloc(NULL, VPX_IMG_FMT_I420, w, h, 16);
  FILE *f = fopen(path, "wb");
  for (int n = 0; n < 60; n++) {
    fill(img, screen, n);
    if (vpx_codec_encode(&ctx, img, n, 1, 0, VPX_DL_REALTIME)) exit(1);
    vpx_codec_iter_t it = NULL;
    const vpx_codec_cx_pkt_t *p;
    while ((p = vpx_codec_get_cx_data(&ctx, &it))) {
      if (p->kind != VPX_CODEC_CX_FRAME_PKT) continue;
      unsigned len = (unsigned)p->data.frame.sz;
      fwrite(&len, 4, 1, f);
      fputc((p->data.frame.flags & VPX_FRAME_IS_KEY) != 0, f);
      fwrite(p->data.frame.buf, 1, len, f);
    }
  }
  fclose(f);
}

int main(void) {
  clip("screen0.vp9", 0, 1920, 1080);
  clip("screen1.vp9", 1, 1280, 720);
}
