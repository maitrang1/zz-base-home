// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Spot links, emails and domains so the word steps leave them alone (www stays www, ko@x.com stays)
// Flo: tokOf: the space-free chunk around a position > urlLike: has / or @ or looks like name.tld
// I/O: code points (caller) > slice or bool; pure
// ===================================================================
const std = @import("std");
pub fn tokOf(src: []const u21, pos: usize) []const u21 { var lowz = pos; while (lowz > 0 and src[lowz - 1] != ' ' and src[lowz - 1] != '\n') lowz -= 1; var higz = pos; while (higz < src.len and src[higz] != ' ' and src[higz] != '\n') higz += 1; return src[lowz..higz]; }
pub const Memo = struct { lowz: usize = 0, higz: usize = 0, urlz: bool = false };
pub fn urlAt(memo: *Memo, src: []const u21, pos: usize) bool { if (pos >= memo.lowz and pos < memo.higz) return memo.urlz; var lowz = pos; while (lowz > 0 and src[lowz - 1] != ' ' and src[lowz - 1] != '\n') lowz -= 1; var higz = pos; while (higz < src.len and src[higz] != ' ' and src[higz] != '\n') higz += 1; memo.lowz = lowz; memo.higz = higz; memo.urlz = urlLike(src[lowz..higz]); return memo.urlz; }
fn isAscL(cpz: u21) bool { return cpz < 0x80 and std.ascii.isAlphabetic(@intCast(cpz)); }
pub fn urlLike(tok: []const u21) bool { var lastd: ?usize = null; for (tok, 0..) |cpz, idx| { if (cpz == '/' or cpz == '@') return true; if (cpz == '.' and idx > 0 and idx + 1 < tok.len and tok[idx - 1] < 0x80 and tok[idx + 1] < 0x80 and std.ascii.isAlphanumeric(@intCast(tok[idx - 1])) and std.ascii.isAlphanumeric(@intCast(tok[idx + 1]))) lastd = idx; } const dotz = lastd orelse return false; const tail = tok[dotz + 1 ..]; var lenz: usize = 0; for (tail) |cpz| { if (!isAscL(cpz)) break; lenz += 1; } return lenz >= 2 and lenz <= 6; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
