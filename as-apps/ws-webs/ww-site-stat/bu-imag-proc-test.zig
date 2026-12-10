// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-imag-proc.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-imag-proc.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-imag-proc.zig");
const bc = zsrc.bc;
const ha = zsrc.ha;
const fa = zsrc.fa;
const er = zsrc.er;
const he = zsrc.he;
const CF = zsrc.CF;
const Dim = zsrc.Dim;
const be16 = zsrc.be16;
const be32 = zsrc.be32;
const le16 = zsrc.le16;
const le24 = zsrc.le24;
const dims = zsrc.dims;
const Enc = zsrc.Enc;
const Media = zsrc.Media;
const has = zsrc.has;
const runs = zsrc.runs;
const raster = zsrc.raster;
const Ctx = zsrc.Ctx;
const relOf = zsrc.relOf;
const imgTag = zsrc.imgTag;
const Done = zsrc.Done;
const rewrite = zsrc.rewrite;
test "image sizes from file headers" {
const png = "\x89PNG\r\n\x1a\n\x00\x00\x00\x0dIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x06\x00\x00\x00";
try std.testing.expectEqual(Dim{ .w = 1, .h = 1 }, dims(png).?);
try std.testing.expectEqual(Dim{ .w = 3, .h = 2 }, dims("GIF89a\x03\x00\x02\x00\x00\x00").?);
const jpg = "\xff\xd8\xff\xe0\x00\x04ab\xff\xc0\x00\x11\x08\x01\xe0\x02\x80\x03\x01\x22\x00";
try std.testing.expectEqual(Dim{ .w = 640, .h = 480 }, dims(jpg).?);
const webp = "RIFF\x00\x00\x00\x00WEBPVP8X\x0a\x00\x00\x00\x00\x00\x00\x00\x2b\x01\x00\xc7\x00\x00";
try std.testing.expectEqual(Dim{ .w = 300, .h = 200 }, dims(webp).?);
try std.testing.expectEqual(@as(?Dim, null), dims("not an image at all, sorry"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
