// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The one C adapter: JPEG XL bytes to JPEG bytes (libjxl decoder, sRGB out, then stb_image_write); no files, no globals
// Flo: decoder > basic info (size cap; an animation is refused, one JPEG cannot hold it) > sRGB output profile > 8-bit RGB buffer > JPEG in a growing buffer
// I/O: bytes in > malloc'd JPEG bytes out (free with pxjx_free); returns 0 ok, nonzero = refused
// ===================================================================
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <jxl/decode.h>
#include <jxl/cms.h>
#define STB_IMAGE_WRITE_IMPLEMENTATION
#define STBI_WRITE_NO_STDIO
#include "stb_image_write.h"
#define PIXZ_MAXZ (64ULL << 20)
typedef struct { uint8_t *data; size_t size; size_t room; int bad; } PxBuf;
void pxjx_free(void *ptr) { free(ptr); }
static void pxjp_sink(void *ctx, void *data, int size) { PxBuf *buf = (PxBuf *)ctx; if (buf->bad || size <= 0) return; if (buf->size + (size_t)size > buf->room) { size_t more = buf->room ? buf->room * 2 : 65536; while (more < buf->size + (size_t)size) more *= 2; uint8_t *nxt = (uint8_t *)realloc(buf->data, more); if (!nxt) { buf->bad = 1; return; } buf->data = nxt; buf->room = more; } memcpy(buf->data + buf->size, data, (size_t)size); buf->size += (size_t)size; }
static int pxjx_decode(const uint8_t *src, size_t srcn, uint32_t *wide, uint32_t *high, uint8_t **rgbz) {
JxlDecoder *dec = JxlDecoderCreate(NULL); uint8_t *pix = NULL; int rcod = 1; size_t need = 0; JxlPixelFormat fmtz = { 3, JXL_TYPE_UINT8, JXL_NATIVE_ENDIAN, 0 }; JxlBasicInfo info;
if (!dec) return 1;
if (JxlDecoderSubscribeEvents(dec, JXL_DEC_BASIC_INFO | JXL_DEC_COLOR_ENCODING | JXL_DEC_FULL_IMAGE) != JXL_DEC_SUCCESS) goto done;
JxlDecoderSetCms(dec, *JxlGetDefaultCms());
if (JxlDecoderSetInput(dec, src, srcn) != JXL_DEC_SUCCESS) goto done;
JxlDecoderCloseInput(dec);
for (;;) { JxlDecoderStatus stat = JxlDecoderProcessInput(dec);
if (stat == JXL_DEC_BASIC_INFO) { if (JxlDecoderGetBasicInfo(dec, &info) != JXL_DEC_SUCCESS) goto done; if (info.xsize == 0 || info.ysize == 0 || info.have_animation || info.xsize > 32768 || info.ysize > 32768 || (uint64_t)info.xsize * info.ysize > PIXZ_MAXZ) goto done; *wide = info.xsize; *high = info.ysize; }
else if (stat == JXL_DEC_COLOR_ENCODING) { JxlColorEncoding srgb; memset(&srgb, 0, sizeof(srgb)); srgb.color_space = JXL_COLOR_SPACE_RGB; srgb.white_point = JXL_WHITE_POINT_D65; srgb.primaries = JXL_PRIMARIES_SRGB; srgb.transfer_function = JXL_TRANSFER_FUNCTION_SRGB; srgb.rendering_intent = JXL_RENDERING_INTENT_PERCEPTUAL; JxlDecoderSetOutputColorProfile(dec, &srgb, NULL, 0); }
else if (stat == JXL_DEC_NEED_IMAGE_OUT_BUFFER) { if (JxlDecoderImageOutBufferSize(dec, &fmtz, &need) != JXL_DEC_SUCCESS) goto done; pix = (uint8_t *)malloc(need); if (!pix) goto done; if (JxlDecoderSetImageOutBuffer(dec, &fmtz, pix, need) != JXL_DEC_SUCCESS) goto done; }
else if (stat == JXL_DEC_FULL_IMAGE) { continue; }
else if (stat == JXL_DEC_SUCCESS) { if (!pix) goto done; *rgbz = pix; pix = NULL; rcod = 0; goto done; }
else goto done; }
done: if (pix) free(pix); JxlDecoderDestroy(dec); return rcod; }
int pxjx_to_jpg(const uint8_t *src, size_t srcn, int qual, uint8_t **outp, size_t *outn) {
uint32_t wide = 0, high = 0; uint8_t *rgbz = NULL; PxBuf buf = { NULL, 0, 0, 0 }; int okay;
if (pxjx_decode(src, srcn, &wide, &high, &rgbz) != 0) return 1;
okay = stbi_write_jpg_to_func(pxjp_sink, &buf, (int)wide, (int)high, 3, rgbz, qual); free(rgbz);
if (!okay || buf.bad || buf.size == 0) { free(buf.data); return 2; }
*outp = buf.data; *outn = buf.size; return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
