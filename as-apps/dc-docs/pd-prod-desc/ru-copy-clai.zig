// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Claims never go public (clai_drop): the phrase leaves the title, the whole line leaves the caption, the whole clause leaves the pitch; the product always keeps its copy
// Flo: lowered text > whole-word phrase spot > drop that word run | line | ". " item
// I/O: clai_drop (caller) + text > text (arena owned); no list = text unchanged; pure, no disk, no clock
// ===================================================================
const std = @import("std"); const capt = @import("ru-copy-capt.zig");
// from this code point on a character is a mark or an emoji, never a letter
const CF = .{ .symb = 0x2000 };
// a letter or digit (accented ones too) right at this spot
fn wordAt(text: []const u8, at: usize) bool { if (at >= text.len) return false; const chr = text[at]; if (chr < 128) return std.ascii.isAlphanumeric(chr); const lenz = std.unicode.utf8ByteSequenceLength(chr) catch return false; if (at + lenz > text.len) return false; const cpz = std.unicode.utf8Decode(text[at .. at + lenz]) catch return false; return cpz < CF.symb; }
fn wordBefore(text: []const u8, at: usize) bool { if (at == 0) return false; var pos = at - 1; while (pos > 0 and text[pos] & 0xC0 == 0x80) pos -= 1; return wordAt(text, pos); }
// true = the text holds a listed phrase as whole words, any letter case
pub fn hit(allo: std.mem.Allocator, list: []const []const u8, text: []const u8) !bool { if (list.len == 0) return false; const low = try capt.foldLow(allo, text); for (list) |one| { const mark = try capt.foldLow(allo, one); if (mark.len == 0) continue; var pos: usize = 0; while (std.mem.indexOfPos(u8, low, pos, mark)) |at| : (pos = at + 1) { const headz = wordAt(mark, 0) and wordBefore(low, at); const tailz = !wordBefore(mark, mark.len) or !wordAt(low, at + mark.len); if (!headz and tailz) return true; } } return false; }
// the title loses the shortest run of words that makes a claim
pub fn words(allo: std.mem.Allocator, list: []const []const u8, text: []const u8) ![]const u8 { if (!try hit(allo, list, text)) return text; var left: std.ArrayList([]const u8) = .empty; var iter = std.mem.tokenizeScalar(u8, text, ' '); while (iter.next()) |one| { try left.append(allo, one); var at = left.items.len; while (at > 0) { at -= 1; if (try hit(allo, list, try std.mem.join(allo, " ", left.items[at..]))) { left.shrinkRetainingCapacity(at); break; } } } return std.mem.join(allo, " ", left.items); }
// every piece between seps that holds a claim leaves; empty pieces too
fn keep(allo: std.mem.Allocator, list: []const []const u8, text: []const u8, seps: []const u8) ![]const u8 { var outp: std.ArrayList([]const u8) = .empty; var iter = std.mem.splitSequence(u8, text, seps); while (iter.next()) |one| { if (one.len > 0 and !try hit(allo, list, one)) try outp.append(allo, one); } return std.mem.join(allo, seps, outp.items); }
// caption: lines leave their paragraph, an emptied paragraph leaves no gap
pub fn lines(allo: std.mem.Allocator, list: []const []const u8, text: []const u8) ![]const u8 { if (!try hit(allo, list, text)) return text; var outp: std.ArrayList([]const u8) = .empty; var iter = std.mem.splitSequence(u8, text, "\n\n"); while (iter.next()) |para| { const left = try keep(allo, list, para, "\n"); if (left.len > 0) try outp.append(allo, left); } return std.mem.join(allo, "\n\n", outp.items); }
pub fn items(allo: std.mem.Allocator, list: []const []const u8, text: []const u8) ![]const u8 { if (!try hit(allo, list, text)) return text; return keep(allo, list, text, ". "); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
