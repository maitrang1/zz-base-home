// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The seller's pitch: the clauses of the post the slots do not already show, word for word, minus anything private (any digit, a pitc_drop word, an @)
// Flo: post text > clauses (line, comma, dot, bullet, emoji, " - ") > drop private > drop headings and what the slots already say > the rest joined with ", "
// I/O: post text + pitc_drop + xtra_list + slot values (caller) > slot pitc (arena owned); fails closed: no pitc_drop list = no pitch; pure, no disk, no clock
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const capt = @import("ru-copy-capt.zig");
// stop adding clauses past this size; a clause keeps at least this many words of its own; one that repeats a shown fact needs more
const CF = .{ .maxz = 600, .wrdz = 2, .more = 5, .tail = 3, .symb = 0x2000 };
// bare headings of a seller's list
const HEAD = [_][]const u8{ "trang bị", "ngoại thất", "nội thất", "option", "full option", "xe trang bị", "xe đã đã trang bị", "xe đã trang bị", "trang bị rất nhiều đồ", "nội thất dược trang bị", "nội thất được trang bị", "các hạng mục cam kết", "keo chỉ", "sản xuất", "lăn bánh" };
// a short piece after one of these is the rest of a "no ..." list ("không đâm đụng, ngập nước") and would say the opposite
const NOPE = [_][]const u8{ "không", "ko", "chưa", "chẳng" };
fn negated(allo: std.mem.Allocator, low: []const u8) !bool { const pads = try std.mem.replaceOwned(u8, allo, try spaced(allo, low), " không gian ", " "); for (NOPE) |one| { if (std.mem.indexOf(u8, pads, try spaced(allo, one)) != null) return true; } return false; }
const SEPS = "\n\r!?;|/•:()[]#*\"";
const GAPS = " \t-+=~'_.,&<>^`{}\\$%";
fn digAt(text: []const u8, at: usize) bool { return at < text.len and std.ascii.isDigit(text[at]); }
// bytes the separator at "at" takes, 0 = not a separator
fn sepAt(text: []const u8, at: usize, cpz: u21, lenz: usize) usize { if (cpz >= CF.symb) return lenz; if (cpz > 127) return 0; const chr: u8 = @intCast(cpz); if (std.mem.indexOfScalar(u8, SEPS, chr) != null) return 1; if ((chr == '.' or chr == ',') and !(at > 0 and digAt(text, at - 1) and digAt(text, at + 1))) return 1; if (chr == '-' and at > 0 and text[at - 1] == ' ') return 1; return 0; }
pub fn clauses(allo: std.mem.Allocator, text: []const u8) ![]const []const u8 { var outp: std.ArrayList([]const u8) = .empty; const view = std.unicode.Utf8View.init(text) catch return outp.items; var iter = view.iterator(); var frst: usize = 0; var at: usize = 0; while (iter.nextCodepointSlice()) |one| : (at += one.len) { const cpz = std.unicode.utf8Decode(one) catch continue; const lenz = sepAt(text, at, cpz, one.len); if (lenz == 0) continue; try outp.append(allo, std.mem.trim(u8, text[frst..at], " \t-")); frst = at + lenz; } try outp.append(allo, std.mem.trim(u8, text[frst..], " \t-")); return outp.items; }
// the words of a lowered clause, one space around each, so a marker matches whole words only
fn spaced(allo: std.mem.Allocator, low: []const u8) ![]const u8 { var outp: std.ArrayList(u8) = .empty; try outp.append(allo, ' '); var iter = std.mem.tokenizeAny(u8, low, GAPS); while (iter.next()) |word| { try outp.appendSlice(allo, word); try outp.append(allo, ' '); } return outp.items; }
fn wordz(text: []const u8) usize { var iter = std.mem.tokenizeAny(u8, text, GAPS); var cntz: usize = 0; while (iter.next()) |_| cntz += 1; return cntz; }
fn private(allo: std.mem.Allocator, drop: []const []const u8, low: []const u8) !bool { for (low) |chr| { if (std.ascii.isDigit(chr) or chr == '@') return true; } const pads = try spaced(allo, low); for (drop) |one| { const mark = try spaced(allo, one); if (mark.len > 1 and std.mem.indexOf(u8, pads, mark) != null) return true; } return false; }
fn shownAt(slot: []const u8, vals: [][]const u8) []const u8 { for (cfgz.SLOT, 0..) |name, indx| { if (std.mem.eql(u8, name, slot)) return vals[indx]; } return ""; }
// true = a heading, too short, or little more than a fact the caption already shows
fn said(allo: std.mem.Allocator, rows: []const []const []const u8, vals: [][]const u8, low: []const u8) !bool { for (HEAD) |one| { if (std.mem.eql(u8, one, low)) return true; } var rest = low; var cutz = false; for (rows) |row| { if (row.len < 3 or std.mem.indexOf(u8, shownAt(row[0], vals), row[1]) == null) continue; for (row[2..]) |word| { if (word.len == 0 or std.mem.indexOf(u8, rest, word) == null) continue; rest = try std.mem.replaceOwned(u8, allo, rest, word, " "); cutz = true; } } return wordz(rest) < @as(usize, if (cutz) CF.more else CF.wrdz); }
pub fn pitchOf(allo: std.mem.Allocator, drop: []const []const u8, rows: []const []const []const u8, vals: [][]const u8, text: []const u8) ![]const u8 { if (drop.len == 0) return ""; var outp: std.ArrayList(u8) = .empty; var seen: std.ArrayList([]const u8) = .empty; var nega = false; const bran = try capt.foldLow(allo, shownAt("bran", vals)); next: for (try clauses(allo, text)) |clau| { const low = try capt.foldLow(allo, clau); if (low.len == 0) continue; const tail = nega and wordz(low) <= CF.tail; nega = tail or try negated(allo, low); if (tail or try private(allo, drop, low) or try said(allo, rows, vals, low)) continue; if (bran.len > 0 and std.mem.indexOf(u8, low, bran) != null) continue; for (seen.items) |one| { if (std.mem.eql(u8, one, low)) continue :next; } if (outp.items.len + clau.len > CF.maxz) break; try seen.append(allo, low); if (outp.items.len > 0) try outp.appendSlice(allo, ", "); try outp.appendSlice(allo, clau); } return capt.upFirst(allo, outp.items); }
// slot pitc into vals, after the other slots are filled
pub fn fill(allo: std.mem.Allocator, nich: cfgz.Nich, text: []const u8, vals: [][]const u8) !void { for (cfgz.SLOT, 0..) |name, indx| { if (std.mem.eql(u8, name, "pitc")) vals[indx] = try pitchOf(allo, nich.pitc_drop, nich.xtra_list, vals, text); } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
