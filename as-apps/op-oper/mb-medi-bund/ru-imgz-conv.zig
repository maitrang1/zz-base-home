// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Turn a downloaded JPEG XL file into a JPEG in place (the Zig face of ru-imgz-glue.c)
// Flo: read file > pxjx_to_jpg > write the JPEG over the same file > free both
// I/O: a temp file path + quality (caller) > true = the file is now a JPEG, false = the decoder refused (file untouched)
// ===================================================================
const std = @import("std");
extern fn pxjx_to_jpg(src: [*]const u8, srcn: usize, qual: c_int, outp: *?[*]u8, outn: *usize) c_int;
extern fn pxjx_free(ptr: ?*anyopaque) void;
pub fn toJpg(iozz: std.Io, path: []const u8, qual: u32, maxb: u64) !bool { const allo = std.heap.c_allocator; const byte = try std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(maxb + 1)); defer allo.free(byte); var outp: ?[*]u8 = null; var outn: usize = 0; if (byte.len == 0 or pxjx_to_jpg(byte.ptr, byte.len, @intCast(qual), &outp, &outn) != 0 or outp == null) return false; defer pxjx_free(outp); try std.Io.Dir.cwd().writeFile(iozz, .{ .sub_path = path, .data = outp.?[0..outn] }); return true; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
