// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Extra caption facts from the seller's post (colour, one owner, service history, paint, options...): only the fixed words of xtra_list, only when the post says a trigger phrase and does not turn it down
// Flo: post text in lower case > each xtra_list row [slot, shown, trigger...] > a trigger at a word edge, not denied > one shown word per slot (two different = none, but a two-colour phrase holds its single colours; opts, engz, safe, serv and good keep all)
// I/O: post text + xtra_list (caller) > slot values (arena owned); pure, no disk, no clock
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const capt = @import("ru-copy-capt.zig");
// slots that keep every said word; every other slot holds one
const MANY = [_][]const u8{ "opts", "engz", "safe", "serv", "good" };
// filler words between a "no" and the claim, then the "no" words themselves
const SKIP = [_][]const u8{ "phải", "có", "bị", "hề" };
const NOPE = [_][]const u8{ "không", "ko", "k", "khong", "chưa", "chua", "chẳng", "gần" };
// words before a trigger that make it about something else
const AWAY = [_][2][]const u8{ .{ "colr", "nội thất" }, .{ "colr", "ghế" }, .{ "colr", "da" }, .{ "inte", "nội thất" }, .{ "inte", "ngoại thất" }, .{ "regi", "công ty" }, .{ "regi", "cty" } };
const SEPS = " \t\r\n,.;:!?+()/-|*•";
fn inList(list: []const []const u8, word: []const u8) bool { for (list) |one| { if (std.mem.eql(u8, one, word)) return true; } return false; }
// the word before turns it down: "không đâm", "chưa bảo dưỡng hãng", "gần zin"
fn denied(before: []const u8) bool { var iter = std.mem.splitBackwardsAny(u8, before, SEPS); while (iter.next()) |word| { if (word.len == 0 or inList(&SKIP, word)) continue; return inList(&NOPE, word); } return false; }
fn away(slot: []const u8, before: []const u8) bool { const tail = std.mem.trimEnd(u8, before, SEPS); for (AWAY) |one| { if (std.mem.eql(u8, one[0], slot) and std.mem.endsWith(u8, tail, one[1])) return true; } return false; }
// "sơn zin 95%", "zin gần hết": only partly true, so not said
fn partly(after: []const u8) bool { var iter = std.mem.tokenizeAny(u8, after[0..@min(after.len, 24)], " \t"); const word = iter.next() orelse return false; if (std.mem.indexOfScalar(u8, word, '%') != null) return true; return std.mem.eql(u8, word, "gần") or std.mem.eql(u8, word, "còn"); }
fn edge(low: []const u8, at: usize, lenz: usize) bool { if (at > 0 and std.ascii.isAlphanumeric(low[at - 1])) return false; const end = at + lenz; return end >= low.len or !std.ascii.isAlphanumeric(low[end]); }
fn said(low: []const u8, slot: []const u8, word: []const u8) bool { var pos: usize = 0; while (std.mem.indexOfPos(u8, low, pos, word)) |at| : (pos = at + word.len) { if (edge(low, at, word.len) and !denied(low[0..at]) and !away(slot, low[0..at]) and !partly(low[at + word.len ..])) return true; } return false; }
fn rowSaid(low: []const u8, row: []const []const u8) bool { for (row[2..]) |word| { if (word.len > 0 and said(low, row[0], word)) return true; } return false; }
// two colours said as one ("đen" inside "đen đỏ"): the longer one holds the others; else they disagree
fn widest(hits: []const []const u8) []const u8 { var best: []const u8 = ""; for (hits) |one| { if (one.len > best.len) best = one; } for (hits) |one| { if (std.mem.indexOf(u8, best, one) == null) return ""; } return best; }
// "ghế da" is dropped when "ghế da Napa" is said too
fn fullest(allo: std.mem.Allocator, hits: []const []const u8) ![]const []const u8 { var outp: std.ArrayList([]const u8) = .empty; for (hits) |one| { for (hits) |two| { if (two.len > one.len and std.mem.indexOf(u8, two, one) != null) break; } else try outp.append(allo, one); } return outp.items; }
// the value of one slot: the shown words of every row that is said
pub fn valOf(allo: std.mem.Allocator, rows: []const []const []const u8, low: []const u8, slot: []const u8) ![]const u8 { var hits: std.ArrayList([]const u8) = .empty; for (rows) |row| { if (row.len < 3 or !std.mem.eql(u8, row[0], slot) or inList(hits.items, row[1]) or !rowSaid(low, row)) continue; try hits.append(allo, row[1]); } if (hits.items.len == 0) return ""; if (!inList(&MANY, slot)) return widest(hits.items); return std.mem.join(allo, ", ", try fullest(allo, hits.items)); }
// every xtra slot of the post into vals
pub fn fill(allo: std.mem.Allocator, nich: cfgz.Nich, text: []const u8, vals: [][]const u8) !void { if (nich.xtra_list.len == 0) return; const low = try capt.foldLow(allo, text); for (cfgz.XTRA) |slot| { for (cfgz.SLOT, 0..) |name, indx| { if (std.mem.eql(u8, name, slot)) vals[indx] = try valOf(allo, nich.xtra_list, low, slot); } } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
