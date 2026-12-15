// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Refuse AI copy that breaks a public-post rule
// Flo: title one line > empty and length > phone > link > every number is from the rule text > year and price kept > claim > private data > title not repeated
// I/O: AI title + body, the rule text they came from, caps > ?reason (line empty long phon link numb fact clai priv dupl); pure
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const tmpl = @import("ru-copy-tmpl.zig"); const capt = @import("ru-copy-capt.zig"); const clai = @import("ru-copy-clai.zig"); const priv = @import("ru-copy-priv.zig");
const CF = .{ .phon = 9, .link = [_][]const u8{ "http", "www.", ".com", ".vn", ".net", "zalo.me", "@" } };
pub const Want = struct { titl: []const u8, body: []const u8, year: []const u8 = "", price: []const u8 = "", titl_maxz: usize, body_maxz: usize };
// every digit run, with the dots and commas inside it removed: 70.000 = 70000
pub fn nums(allo: std.mem.Allocator, text: []const u8) ![]const []const u8 { var outp: std.ArrayList([]const u8) = .empty; var cur: std.ArrayList(u8) = .empty; for (text, 0..) |chr, at| { if (std.ascii.isDigit(chr)) { try cur.append(allo, chr); continue; } if ((chr == '.' or chr == ',') and cur.items.len > 0 and at + 1 < text.len and std.ascii.isDigit(text[at + 1])) continue; if (cur.items.len > 0) { try outp.append(allo, try allo.dupe(u8, cur.items)); cur.clearRetainingCapacity(); } } if (cur.items.len > 0) try outp.append(allo, try allo.dupe(u8, cur.items)); return outp.items; }
fn inList(list: []const []const u8, word: []const u8) bool { for (list) |one| { if (std.mem.eql(u8, one, word)) return true; } return false; }
fn allIn(have: []const []const u8, want: []const []const u8) bool { for (want) |one| { if (!inList(have, one)) return false; } return true; }
// a phone: 9+ digits with at most one space, dot or dash between two of them
fn hasTel(text: []const u8) bool { var cntz: usize = 0; for (text, 0..) |chr, at| { if (std.ascii.isDigit(chr)) { cntz += 1; if (cntz >= CF.phon) return true; continue; } const link = (chr == ' ' or chr == '.' or chr == '-' or chr == '_') and cntz > 0 and at + 1 < text.len and std.ascii.isDigit(text[at + 1]); if (!link) cntz = 0; } return false; }
fn hasLink(allo: std.mem.Allocator, text: []const u8) !bool { const lowr = try std.ascii.allocLowerString(allo, text); for (CF.link) |one| { if (std.mem.indexOf(u8, lowr, one) != null) return true; } return false; }
pub fn guard(allo: std.mem.Allocator, nich: cfgz.Nich, want: Want, titl: []const u8, body: []const u8) !?[]const u8 { if (std.mem.indexOfAny(u8, titl, "\r\n") != null) return "line"; if (titl.len == 0 or (want.body.len > 0 and body.len == 0)) return "empty"; if (tmpl.cpLen(titl) > want.titl_maxz or tmpl.cpLen(body) > want.body_maxz) return "long";
const both = try std.mem.concat(allo, u8, &.{ titl, "\n", body }); if (hasTel(both)) return "phon"; if (try hasLink(allo, both)) return "link"; const src = try nums(allo, try std.mem.concat(allo, u8, &.{ want.titl, "\n", want.body })); if (!allIn(src, try nums(allo, both))) return "numb";
const head = try nums(allo, titl); if (want.year.len > 0 and std.mem.indexOf(u8, want.titl, want.year) != null and !inList(head, want.year)) return "fact"; if (std.mem.indexOf(u8, want.titl, want.price) != null and !allIn(head, try nums(allo, want.price))) return "fact";
if (try clai.hit(allo, nich.clai_drop, titl) or try clai.hit(allo, nich.clai_drop, body)) return "clai"; for ([_][]const u8{ titl, body }) |one| { if (!std.mem.eql(u8, try priv.scrub(allo, nich.info_priv, nich.cont_line, one), one)) return "priv"; } if (try capt.captDupl(allo, titl, body)) return "dupl"; return null; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
