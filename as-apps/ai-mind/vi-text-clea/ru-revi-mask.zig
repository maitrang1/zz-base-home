// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Hide phone numbers and long digit runs before text goes to an AI
// Flo: walk the text > at each number start test for a phone (0.. or 84.. or +84.., 9-12 digits, groups of 2-4) or a 10+ digit run > swap it for a tag
// I/O: message text (caller) > new text with [sdt] tags (caller owns); prices like 1.090.123.456 stay
// ===================================================================
const std = @import("std"); const nb = @import("ru-extr-numb.zig");
pub const TAG = "[sdt]";
const CF = .{ .runl = 10, .phmin = 9, .phmax = 11, .phpre = 12, .glen = 4, .ccl = 2 };
fn runEnd(txt: []const u8, at: usize) usize { var idx = at; while (idx < txt.len and nb.isDig(txt[idx])) idx += 1; return idx; }
fn isPhSep(byt: u8) bool { return byt == ' ' or byt == '.' or byt == '-'; }
fn phoneEnd(txt: []const u8, at: usize) ?usize { var end = runEnd(txt, at); const first = end - at; if (first >= CF.runl) return end; const plus = at > 0 and txt[at - 1] == '+'; const pre84 = std.mem.startsWith(u8, txt[at..], "84") and (plus or first == CF.ccl); if (txt[at] != '0' and !plus and !pre84) return null;
const top: usize = if (plus or pre84) CF.phpre else CF.phmax; var total = first; var pos = end; while (pos + 1 < txt.len and isPhSep(txt[pos]) and nb.isDig(txt[pos + 1])) { const gend = runEnd(txt, pos + 1); const glen = gend - (pos + 1); if (glen > CF.glen or total + glen > top) break; total += glen; pos = gend; end = gend; }
if (total < CF.phmin or total > top) return null; return end; }
pub fn maskRun(allo: std.mem.Allocator, text: []const u8) ![]u8 { var out: std.ArrayList(u8) = .empty; errdefer out.deinit(allo); var idx: usize = 0; while (idx < text.len) { if (nb.numStart(text, idx)) { if (phoneEnd(text, idx)) |end| { if (out.items.len > 0 and out.items[out.items.len - 1] == '+') out.items.len -= 1; try out.appendSlice(allo, TAG); idx = end; continue; } const rend = runEnd(text, idx); try out.appendSlice(allo, text[idx..rend]); idx = rend; continue; } try out.append(allo, text[idx]); idx += 1; } return out.toOwnedSlice(allo); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
