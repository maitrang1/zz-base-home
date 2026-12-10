// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Text folding: no case, no Vietnamese marks (đ = d); sold-word match on whole words; normalized caption for repost checks
// Flo: decode UTF-8 > fold each code point > encode; sold: fold words once > whole-word or phrase search; norm: fold > letters and digits only, one space between
// I/O: text (caller) > folded text / bool / normalized text (allocator owned); pure
// ===================================================================
const std = @import("std"); const viet = @import("ec-viet-tabl.zig"); const utf8 = @import("ec-utf8-code.zig");
const CF = .{ .base = "aaaeeiooouuy" };
fn foldCp(cpz: u21) u21 { const low = viet.lowzOf(cpz); if (low == viet.D_LOW) return 'd'; if (viet.decomp(low)) |pie| return CF.base[pie.vowl]; return low; }
pub fn foldText(allo: std.mem.Allocator, text: []const u8) ![]u8 { var bad: u32 = 0; const cps = try utf8.decode(allo, text, true, &bad); for (cps) |*item| item.* = foldCp(item.*); return utf8.encode(allo, cps); }
pub fn foldList(allo: std.mem.Allocator, words: []const []const u8) ![]const []const u8 { var outp: std.ArrayList([]const u8) = .empty; for (words) |item| try outp.append(allo, try foldText(allo, item)); return outp.items; }
fn wordByte(byt: u8) bool { return std.ascii.isAlphanumeric(byt) or byt >= 0x80; }
fn hasWord(hay: []const u8, needle: []const u8) bool { if (needle.len == 0) return false; var from: usize = 0; while (std.mem.indexOfPos(u8, hay, from, needle)) |at| { const befo = at == 0 or !wordByte(hay[at - 1]); const aftr = at + needle.len == hay.len or !wordByte(hay[at + needle.len]); if (befo and aftr) return true; from = at + 1; } return false; }
// words must be folded already (foldList); true if the text holds one of them as a whole word or phrase
pub fn hasAny(allo: std.mem.Allocator, text: []const u8, words: []const []const u8) !bool { if (words.len == 0 or text.len == 0) return false; const hay = try foldText(allo, text); for (words) |item| { if (hasWord(hay, item)) return true; } return false; }
// ASCII letters and digits only (Vietnamese is folded to ASCII first; emoji and marks drop out)
pub fn normText(allo: std.mem.Allocator, text: []const u8) ![]u8 { const fold = try foldText(allo, text); var outp: std.ArrayList(u8) = .empty; var gap = false; for (fold) |byt| { if (std.ascii.isAlphanumeric(byt)) { if (gap and outp.items.len > 0) try outp.append(allo, ' '); gap = false; try outp.append(allo, byt); } else gap = true; } return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
