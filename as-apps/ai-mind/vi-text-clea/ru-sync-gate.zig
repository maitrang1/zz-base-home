// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Cars gate: does a message belong to the cars set (thread list AND words, both optional)
// Flo: gateMake folds the words (no case, no accents) > pass: thread in list? > text holds a whole word or phrase?
// I/O: thread id + cleaned text (caller) > bool; pure; empty list = no limit
// ===================================================================
const std = @import("std"); const viet = @import("ec-viet-tabl.zig"); const utf8 = @import("ec-utf8-code.zig");
const CF = .{ .base = "aaaeeiooouuy" };
pub const Gate = struct { thre: []const []const u8, words: []const []const u8 };
fn foldCp(cpz: u21) u21 { const low = viet.lowzOf(cpz); if (low == viet.D_LOW) return 'd'; if (viet.decomp(low)) |pie| return CF.base[pie.vowl]; return low; }
pub fn foldText(allo: std.mem.Allocator, text: []const u8) ![]u8 { var bad: u32 = 0; const cps = try utf8.decode(allo, text, true, &bad); for (cps) |*item| item.* = foldCp(item.*); return utf8.encode(allo, cps); }
pub fn gateMake(allo: std.mem.Allocator, thre: []const []const u8, words: []const []const u8) !Gate { var fold: std.ArrayList([]const u8) = .empty; for (words) |item| try fold.append(allo, try foldText(allo, item)); return .{ .thre = thre, .words = fold.items }; }
fn wordByte(byt: u8) bool { return byt >= 0x80 or std.ascii.isAlphanumeric(byt); }
fn hasWord(hay: []const u8, needle: []const u8) bool { if (needle.len == 0) return false; var from: usize = 0; while (std.mem.indexOfPos(u8, hay, from, needle)) |at| { const befo = at == 0 or !wordByte(hay[at - 1]); const aftr = at + needle.len == hay.len or !wordByte(hay[at + needle.len]); if (befo and aftr) return true; from = at + 1; } return false; }
pub fn threOk(self: Gate, thre: []const u8) bool { if (self.thre.len == 0) return true; for (self.thre) |item| { if (std.mem.eql(u8, item, thre)) return true; } return false; }
pub fn pass(self: Gate, allo: std.mem.Allocator, thre: []const u8, text: []const u8) !bool { if (!threOk(self, thre)) return false; if (self.words.len == 0) return true; const hay = try foldText(allo, text); for (self.words) |item| { if (hasWord(hay, item)) return true; } return false; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
