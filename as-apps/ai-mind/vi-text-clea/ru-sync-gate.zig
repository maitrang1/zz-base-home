// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Cars gate: does a message belong to the cars set (thread list AND words, both optional)
// Flo: gateMake splits each word (fold, marks, tone) > pass: thread in list? > text holds a whole word or phrase, no case; a word typed without accents on either side matches any accents, with accents on both sides marks and tone must agree (bán: ban, BÁN yes; bạn, bàn no)
// I/O: thread id + cleaned text (caller) > bool; pure; empty list = no limit
// ===================================================================
const std = @import("std"); const viet = @import("ec-viet-tabl.zig"); const utf8 = @import("ec-utf8-code.zig");
const CF = .{ .base = "aaaeeiooouuy" };
// fold = no case, no accents (đ = d) · keyz = no case, no tone (vowel marks and đ kept) · tone = 0 none, else the tone of the letter
pub const Spli = struct { fold: []const u21, keyz: []const u21, tone: []const u8 };
pub const Gate = struct { thre: []const []const u8, words: []const Spli };
fn keyzCp(low: u21) u21 { if (viet.decomp(low)) |pie| return viet.comp(pie.vowl, false, 0); return low; }
fn foldCp(cpz: u21) u21 { const low = viet.lowzOf(cpz); if (low == viet.D_LOW) return 'd'; if (viet.decomp(low)) |pie| return CF.base[pie.vowl]; return low; }
pub fn foldText(allo: std.mem.Allocator, text: []const u8) ![]u8 { var bad: u32 = 0; const cps = try utf8.decode(allo, text, true, &bad); for (cps) |*item| item.* = foldCp(item.*); return utf8.encode(allo, cps); }
pub fn spliMake(allo: std.mem.Allocator, text: []const u8) !Spli { var bad: u32 = 0; const cps = try utf8.decode(allo, text, true, &bad); const fol = try allo.alloc(u21, cps.len); const key = try allo.alloc(u21, cps.len); const ton = try allo.alloc(u8, cps.len); for (cps, 0..) |cpz, idx| { const low = viet.lowzOf(cpz); fol[idx] = foldCp(cpz); key[idx] = keyzCp(low); ton[idx] = viet.toneOf(low); } return .{ .fold = fol, .keyz = key, .tone = ton }; }
pub fn gateMake(allo: std.mem.Allocator, thre: []const []const u8, words: []const []const u8) !Gate { var list: std.ArrayList(Spli) = .empty; for (words) |item| try list.append(allo, try spliMake(allo, item)); return .{ .thre = thre, .words = list.items }; }
fn wordCp(cpz: u21) bool { return cpz < 0x80 and std.ascii.isAlphabetic(@intCast(cpz)); }
fn plain(spl: Spli, at: usize, len: usize) bool { for (at..at + len) |idx| { if (spl.keyz[idx] != spl.fold[idx] or spl.tone[idx] != 0) return false; } return true; }
fn toneTok(spl: Spli, at: usize, len: usize) u8 { for (spl.tone[at .. at + len]) |item| { if (item != 0) return item; } return 0; }
// one word of the phrase: either side typed without accents = ok; else marks per letter and the word's tone (any letter carries it: hòa = hoà) must agree
fn tokOk(hay: Spli, hat: usize, ned: Spli, nat: usize, len: usize) bool { if (plain(ned, nat, len) or plain(hay, hat, len)) return true; return std.mem.eql(u21, hay.keyz[hat .. hat + len], ned.keyz[nat .. nat + len]) and toneTok(hay, hat, len) == toneTok(ned, nat, len); }
fn markOk(hay: Spli, at: usize, ned: Spli) bool { var beg: usize = 0; while (beg < ned.fold.len) { if (!wordCp(ned.fold[beg])) { beg += 1; continue; } var end = beg; while (end < ned.fold.len and wordCp(ned.fold[end])) end += 1; if (!tokOk(hay, at + beg, ned, beg, end - beg)) return false; beg = end; } return true; }
fn hasWord(hay: Spli, ned: Spli) bool { const len = ned.fold.len; if (len == 0) return false; var from: usize = 0; while (std.mem.indexOfPos(u21, hay.fold, from, ned.fold)) |at| { const befo = at == 0 or !wordCp(hay.fold[at - 1]); const aftr = at + len == hay.fold.len or !wordCp(hay.fold[at + len]); if (befo and aftr and markOk(hay, at, ned)) return true; from = at + 1; } return false; }
pub fn threOk(self: Gate, thre: []const u8) bool { if (self.thre.len == 0) return true; for (self.thre) |item| { if (std.mem.eql(u8, item, thre)) return true; } return false; }
pub fn pass(self: Gate, allo: std.mem.Allocator, thre: []const u8, text: []const u8) !bool { if (!threOk(self, thre)) return false; if (self.words.len == 0) return true; const hay = try spliMake(allo, text); for (self.words) |item| { if (hasWord(hay, item)) return true; } return false; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
