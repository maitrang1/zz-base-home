// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The seller's pitch: the clauses of the post, word for word (never cut; a repeat leaves our facts instead), minus anything private (any digit, a pitc_drop word, an @)
// Flo: post text > clauses (line, comma, dot, bullet, emoji, " - ") > drop private > drop headings and what the slots already say > the rest joined with ", "
// I/O: post text + pitc_drop + xtra_list + slot values (caller) > slot pitc (arena owned); fails closed: no pitc_drop list = no pitch; pure, no disk, no clock
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const capt = @import("ru-copy-capt.zig");
// our slots a repeat of the pitch may leave: the unlabeled ones and the equipment list
const BARE = [_][]const u8{ "opts", "owne","hist", "pain", "regi", "tyre", "plac", "engz", "tryz", "newz", "zinx", "safe", "good", "spar", "inew", "warr", "insu", "chrg", "vatz", "serv", "regy" };
// stop adding clauses past this size; a clause needs this many words; a "no" list tail is this short
const CF = .{ .maxz = 900, .wrdz = 2, .tail = 3, .symb = 0x2000 };
// bare headings of a seller's list
const HEAD = [_][]const u8{ "trang bị", "ngoại thất", "nội thất", "option", "full option", "xe trang bị", "xe đã đã trang bị", "xe đã trang bị", "trang bị rất nhiều đồ", "nội thất dược trang bị", "nội thất được trang bị", "các hạng mục cam kết", "keo chỉ", "sản xuất", "lăn bánh", "cực thấp" };
// a short piece after one of these is the rest of a "no ..." list ("không đâm đụng, ngập nước") and would say the opposite
const NOPE = [_][]const u8{ "không", "ko", "chưa", "chẳng" };
fn negated(allo: std.mem.Allocator, low: []const u8) !bool { const pads = try std.mem.replaceOwned(u8, allo, try spaced(allo, low), " không gian ", " "); for (NOPE) |one| { if (std.mem.indexOf(u8, pads, try spaced(allo, one)) != null) return true; } return false; }
const SEPS = "\n\r!?;|/•:()[]#*\"";
const GAPS = " \t-+=~'_.,&<>^`{}\\$%";
fn digAt(text: []const u8, at: usize) bool { return at < text.len and std.ascii.isDigit(text[at]); }
// bytes the separator at "at" takes, 0 = not a separator
fn sepAt(text: []const u8, at: usize, cpz: u21, lenz: usize) usize { if (cpz >= CF.symb) return lenz; if (cpz > 127) return 0; const chr: u8 = @intCast(cpz); if (chr == '/' and at > 0 and at + 1 < text.len and text[at - 1] != ' ' and text[at + 1] != ' ') return 0; if (std.mem.indexOfScalar(u8, SEPS, chr) != null) return 1; if ((chr == '.' or chr == ',') and !(at > 0 and digAt(text, at - 1) and digAt(text, at + 1))) return 1; if (chr == '-' and at > 0 and text[at - 1] == ' ') return 1; return 0; }
pub fn clauses(allo: std.mem.Allocator, text: []const u8) ![]const []const u8 { var outp: std.ArrayList([]const u8) = .empty; const view = std.unicode.Utf8View.init(text) catch return outp.items; var iter = view.iterator(); var frst: usize = 0; var at: usize = 0; while (iter.nextCodepointSlice()) |one| : (at += one.len) { const cpz = std.unicode.utf8Decode(one) catch continue; const lenz = sepAt(text, at, cpz, one.len); if (lenz == 0) continue; try outp.append(allo, std.mem.trim(u8, text[frst..at], " \t-=>")); frst = at + lenz; } try outp.append(allo, std.mem.trim(u8, text[frst..], " \t-=>")); return outp.items; }
// the words of a lowered clause, one space around each, so a marker matches whole words only
fn spaced(allo: std.mem.Allocator, low: []const u8) ![]const u8 { var outp: std.ArrayList(u8) = .empty; try outp.append(allo, ' '); var iter = std.mem.tokenizeAny(u8, low, GAPS); while (iter.next()) |word| { try outp.appendSlice(allo, word); try outp.append(allo, ' '); } return outp.items; }
fn wordz(text: []const u8) usize { var iter = std.mem.tokenizeAny(u8, text, GAPS); var cntz: usize = 0; while (iter.next()) |_| cntz += 1; return cntz; }
fn private(allo: std.mem.Allocator, drop: []const []const u8, low: []const u8) !bool { for (low) |chr| { if (std.ascii.isDigit(chr) or chr == '@') return true; } const pads = try spaced(allo, low); for (drop) |one| { const mark = try spaced(allo, one); if (mark.len > 1 and std.mem.indexOf(u8, pads, mark) != null) return true; } return false; }
fn shownAt(slot: []const u8, vals: [][]const u8) []const u8 { for (cfgz.SLOT, 0..) |name, indx| { if (std.mem.eql(u8, name, slot)) return vals[indx]; } return ""; }
// true = a heading, too short, or exactly a fact the caption already shows
fn said(allo: std.mem.Allocator, rows: []const []const []const u8, vals: [][]const u8, low: []const u8) !bool { if (wordz(low) < CF.wrdz) return true; for (HEAD) |one| { if (std.mem.eql(u8, one, low)) return true; } for (rows) |row| { if (row.len < 3 or !isItem(shownAt(row[0], vals), row[1])) continue; if (std.mem.eql(u8, try capt.foldLow(allo, row[1]), low)) return true; } return false; }
// the seller's clauses stay word for word; only private ones, headings and exact repeats stay out
pub fn pitchOf(allo: std.mem.Allocator, drop: []const []const u8, rows: []const []const []const u8, vals: [][]const u8, text: []const u8) ![]const u8 { if (drop.len == 0) return ""; var outp: std.ArrayList(u8) = .empty; var seen: std.ArrayList([]const u8) = .empty; var nega = false; const bran = try capt.foldLow(allo, shownAt("bran", vals)); next: for (try clauses(allo, text)) |clau| { const low = try capt.foldLow(allo, clau); if (low.len == 0) continue; const tail = nega and wordz(low) <= CF.tail; nega = tail or try negated(allo, low); if (tail or try private(allo, drop, low) or try said(allo, rows, vals, low)) continue; if (bran.len > 0 and std.mem.indexOf(u8, low, bran) != null) continue; for (seen.items) |one| { if (std.mem.eql(u8, one, low)) continue :next; } if (outp.items.len + clau.len > CF.maxz) break; try seen.append(allo, low); if (outp.items.len > 0) try outp.appendSlice(allo, ", "); try outp.appendSlice(allo, clau); } return capt.upFirst(allo, outp.items); }
fn edge(chr: u8) bool { return chr == ' ' or chr == ',' or chr == '/'; }
// word is in text as whole words
fn holds(text: []const u8, word: []const u8) bool { if (word.len == 0) return false; var pos: usize = 0; while (std.mem.indexOfPos(u8, text, pos, word)) |at| : (pos = at + 1) { const end = at + word.len; if ((at == 0 or edge(text[at - 1])) and (end == text.len or edge(text[end]))) return true; } return false; }
fn anyHeld(text: []const u8, words: []const []const u8) bool { for (words) |word| { if (holds(text, word)) return true; } return false; }
// item is one whole entry of a ", " joined slot value, never a piece of a longer one
fn isItem(list: []const u8, item: []const u8) bool { const at = std.mem.indexOf(u8, list, item) orelse return false; const end = at + item.len; return item.len > 0 and (at == 0 or std.mem.endsWith(u8, list[0..at], ", ")) and (end == list.len or std.mem.startsWith(u8, list[end..], ", ")); }
// one item out of a ", " joined slot value
fn without(allo: std.mem.Allocator, list: []const u8, item: []const u8) ![]const u8 { const at = std.mem.indexOf(u8, list, item) orelse return list; const head = std.mem.trimEnd(u8, list[0..at], ", "); const tail = std.mem.trimStart(u8, list[at + item.len ..], ", "); return if (head.len > 0 and tail.len > 0) std.mem.concat(allo, u8, &.{ head, ", ", tail }) else std.mem.concat(allo, u8, &.{ head, tail }); }
// true = the pitch already holds these words, or the wording pitc_dupl pairs with them
fn doubled(allo: std.mem.Allocator, dupl: []const []const []const u8, pitc: []const u8, ours: []const u8) !bool { if (holds(pitc, try capt.foldLow(allo, ours))) return true; for (dupl) |row| { if (row.len < 2 or !std.mem.eql(u8, row[0], ours)) continue; for (row[1..]) |word| { if (holds(pitc, word)) return true; } } return false; }
// a repeat leaves our facts, never the seller's words (labeled ones: colour, city, engine data stay); equipment also counts as repeated in any of its trigger wordings
pub fn dedupe(allo: std.mem.Allocator, dupl: []const []const []const u8, rows: []const []const []const u8, vals: [][]const u8, pitc: []const u8) !void { const low = try capt.foldLow(allo, pitc); for (rows) |row| { if (row.len < 3) continue; for (BARE) |slot| { if (!std.mem.eql(u8, slot, row[0])) continue; for (cfgz.SLOT, 0..) |name, indx| { if (std.mem.eql(u8, name, slot) and isItem(vals[indx], row[1]) and (try doubled(allo, dupl, low, row[1]) or (std.mem.eql(u8, slot, "opts") and anyHeld(low, row[2..])))) vals[indx] = try without(allo, vals[indx], row[1]); } } } }
// slot pitc into vals after the other slots are filled, then our repeats of it leave
pub fn fill(allo: std.mem.Allocator, nich: cfgz.Nich, text: []const u8, vals: [][]const u8) !void { for (cfgz.SLOT, 0..) |name, indx| { if (!std.mem.eql(u8, name, "pitc")) continue; vals[indx] = try pitchOf(allo, nich.pitc_drop, nich.xtra_list, vals, text); try dedupe(allo, nich.pitc_dupl, nich.xtra_list, vals, vals[indx]); } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
