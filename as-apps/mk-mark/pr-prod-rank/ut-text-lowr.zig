// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Lower-case any text, Vietnamese letters included
// Flo: read each letter > lower it > write it out
// I/O: text (UTF-8) > lower-case copy (allocated); text that is not UTF-8 stays as it is
// ===================================================================
const std = @import("std");
const CF = .{ .gapz = 32, .latl = 0xC0, .lath = 0xDE, .lmul = 0xD7, .vial = 0x1EA0, .viah = 0x1EF9, .pair = [_]u21{ 0x110, 0x102, 0x1A0, 0x1AF } };
fn pairUp(cpz: u21) bool { for (CF.pair) |one| { if (cpz == one) return true; } return false; }
fn lowCp(cpz: u21) u21 { if (cpz >= 'A' and cpz <= 'Z') return cpz + CF.gapz; if (cpz >= CF.latl and cpz <= CF.lath and cpz != CF.lmul) return cpz + CF.gapz; if (pairUp(cpz)) return cpz + 1; if (cpz >= CF.vial and cpz <= CF.viah and cpz % 2 == 0) return cpz + 1; return cpz; }
pub fn foldLow(allo: std.mem.Allocator, text: []const u8) ![]const u8 { var outp: std.ArrayList(u8) = .empty; const view = std.unicode.Utf8View.init(text) catch return text; var iter = view.iterator(); while (iter.nextCodepoint()) |cpz| { var buf: [4]u8 = undefined; const lenz = try std.unicode.utf8Encode(lowCp(cpz), &buf); try outp.appendSlice(allo, buf[0..lenz]); } return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
