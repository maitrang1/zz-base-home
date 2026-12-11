// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Guard for AI copy: refuse empty or too long text, a phone number or a link it made up, or a missing fact (year, price, code) the rule copy holds
// Flo: text minus the shop's own contact line > empty > length (characters) > digit run (phone) > link marks > each must-have fact present > null = ok, else the reason word
// I/O: text + cap + contact line + must-have facts (caller) > ?reason (empty long phon link fact); pure
// ===================================================================
const std = @import("std"); const tmpl = @import("ru-copy-tmpl.zig");
const CF = .{ .phon = 9, .link = [_][]const u8{ "http", "www.", ".com", ".vn", ".net", "zalo.me", "@" } };
// longest run of digits, letting one space, dot or dash sit between two digits (0912 345 678 = 10)
pub fn digitRun(text: []const u8) usize { var best: usize = 0; var cntz: usize = 0; var indx: usize = 0; while (indx < text.len) : (indx += 1) { const chr = text[indx]; if (std.ascii.isDigit(chr)) { cntz += 1; best = @max(best, cntz); continue; } const join = (chr == ' ' or chr == '.' or chr == '-') and cntz > 0 and indx + 1 < text.len and std.ascii.isDigit(text[indx + 1]); if (!join) cntz = 0; } return best; }
fn hasLink(allo: std.mem.Allocator, text: []const u8) !bool { const lowr = try std.ascii.allocLowerString(allo, text); for (CF.link) |one| { if (std.mem.indexOf(u8, lowr, one) != null) return true; } return false; }
// the shop's own contact line may carry a phone or link: it is taken out before the checks
fn dropCont(allo: std.mem.Allocator, text: []const u8, cont: []const u8) ![]const u8 { if (cont.len == 0) return text; return std.mem.replaceOwned(u8, allo, text, cont, ""); }
// km and prices are written with dots (110.000 km) and never reach 9 digits; a run of 9+ digits is a phone
pub fn guard(allo: std.mem.Allocator, text: []const u8, maxz: usize, cont: []const u8, must: []const []const u8) !?[]const u8 { const trim = std.mem.trim(u8, text, " \r\n\t"); if (trim.len == 0) return "empty"; if (tmpl.cpLen(trim) > maxz) return "long"; const rest = try dropCont(allo, trim, cont); if (digitRun(rest) >= CF.phon) return "phon"; if (try hasLink(allo, rest)) return "link"; for (must) |one| { if (one.len > 0 and std.mem.indexOf(u8, trim, one) == null) return "fact"; } return null; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
