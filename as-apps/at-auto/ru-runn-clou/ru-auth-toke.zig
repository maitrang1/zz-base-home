// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Bearer token check, constant time
// Flo: header must start with "Bearer " > compare every byte of the longer side (no early exit) > equal only if length and bytes match
// I/O: expected token + Authorization header value > bool; an empty expected token never matches
// ===================================================================
const std = @import("std");
const CF = .{ .pref = "Bearer " };
pub fn tokeOkay(expe: []const u8, head: ?[]const u8) bool { if (expe.len == 0) return false; const valu = head orelse return false; if (!std.ascii.startsWithIgnoreCase(valu, CF.pref)) return false; return sameCons(expe, std.mem.trim(u8, valu[CF.pref.len..], " \t")); }
fn sameCons(left: []const u8, righ: []const u8) bool { var diff: usize = left.len ^ righ.len; const lenz = @max(left.len, righ.len); var inde: usize = 0; while (inde < lenz) : (inde += 1) { const chaa: u8 = if (inde < left.len) left[inde] else 0; const chab: u8 = if (inde < righ.len) righ[inde] else 0; diff |= @as(usize, chaa ^ chab); } return diff == 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
