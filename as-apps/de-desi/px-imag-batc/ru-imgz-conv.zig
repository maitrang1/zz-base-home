// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Thin Zig face of the C adapter: decode a JPEG XL photo to RGB, encode RGB to JPEG
// Flo: bytes > pxjx_decode > Rgb (copied into the caller's allocator, the C buffer freed) | Rgb > pxjp_encode > JPEG bytes (copied, C buffer freed)
// I/O: bytes (caller) > Rgb / JPEG bytes (allocator owned); BadImage when the decoder or encoder refuses
// ===================================================================
const std = @import("std");
extern fn pxjx_decode(src: [*]const u8, srcn: usize, wide: *u32, high: *u32, rgbz: *?[*]u8) c_int;
extern fn pxjx_free(ptr: ?*anyopaque) void;
extern fn pxjp_encode(rgbz: [*]const u8, wide: u32, high: u32, qual: c_int, outp: *?[*]u8, outn: *usize) c_int;
pub const Rgb = struct { wide: u32, high: u32, pixz: []u8 };
pub fn isJxl(head: []const u8) bool { if (head.len >= 2 and head[0] == 0xFF and head[1] == 0x0A) return true; return head.len >= 12 and std.mem.eql(u8, head[0..12], "\x00\x00\x00\x0cJXL \x0d\x0a\x87\x0a"); }
pub fn decode(allo: std.mem.Allocator, byte: []const u8) !Rgb { if (byte.len == 0) return error.BadImage; var wide: u32 = 0; var high: u32 = 0; var rgbz: ?[*]u8 = null; if (pxjx_decode(byte.ptr, byte.len, &wide, &high, &rgbz) != 0 or rgbz == null) return error.BadImage; defer pxjx_free(rgbz); const size = @as(usize, wide) * high * 3; return .{ .wide = wide, .high = high, .pixz = try allo.dupe(u8, rgbz.?[0..size]) }; }
pub fn encodeJpg(allo: std.mem.Allocator, rgbz: Rgb, qual: u32) ![]u8 { if (rgbz.pixz.len != @as(usize, rgbz.wide) * rgbz.high * 3) return error.BadImage; var outp: ?[*]u8 = null; var outn: usize = 0; if (pxjp_encode(rgbz.pixz.ptr, rgbz.wide, rgbz.high, @intCast(qual), &outp, &outn) != 0 or outp == null) return error.BadImage; defer pxjx_free(outp); return allo.dupe(u8, outp.?[0..outn]); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
