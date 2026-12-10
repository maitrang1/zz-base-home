// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: A newer line for a message that is already final: a recall marks it (all recalled = bundle stat recl); an edit re-merges the bundle's text and fields, never re-splits
// Flo: member of a bundle? (events and orphans stay as they are) > recall: mark member + maybe bundle > edit: members' current texts + fields from the niche DB > fields reset + rewritten > text + warn edit
// I/O: Work + key + message + line number (caller) > updated rows in our DB (inside the caller's transaction); returns what it did
// ===================================================================
const std = @import("std"); const ob = @import("st-bund-sqli.zig"); const sr = @import("st-srcz-read.zig"); const wr = @import("ru-bund-writ.zig");
pub const Done = enum { none, recl, edit };
fn warnAdd(allo: std.mem.Allocator, have: []const u8, flag: []const u8) ![]const u8 { var iter = std.mem.splitScalar(u8, have, ','); while (iter.next()) |one| { if (std.mem.eql(u8, one, flag)) return have; } if (have.len == 0) return allo.dupe(u8, flag); return std.fmt.allocPrint(allo, "{s},{s}", .{ have, flag }); }
pub const Fv = struct { name: []const u8, valu: []const u8, mess: []const u8 };
// one more caption member: a later value wins; true = it differed from an earlier one
pub fn fildAdd(allo: std.mem.Allocator, flds: *std.ArrayList(Fv), got: []const sr.Fild, mess: []const u8) !bool { var clsh = false; for (got) |fff| { var seen = false; for (flds.items) |*have| { if (std.mem.eql(u8, have.name, fff.name)) { if (!std.mem.eql(u8, have.valu, fff.valu)) clsh = true; have.valu = fff.valu; have.mess = mess; seen = true; } } if (!seen) try flds.append(allo, .{ .name = fff.name, .valu = fff.valu, .mess = mess }); } return clsh; }
fn remerge(wk: *wr.Work, key: ob.Key, bund: []const u8) !void { const list = try wk.out.membList(wk.allo, bund); var text: std.ArrayList(u8) = .empty; var flds: std.ArrayList(Fv) = .empty; var clsh = false;
for (list) |one| { if (std.mem.eql(u8, one.kind, "medi")) continue; const got = try wk.srcz.textOne(wk.allo, key.acct, key.thre, one.mess) orelse continue; if (got.recl) continue; if (got.text.len > 0) { if (text.items.len > 0) try text.append(wk.allo, '\n'); try text.appendSlice(wk.allo, got.text); } if (!std.mem.eql(u8, one.kind, "capt")) continue;
if (try fildAdd(wk.allo, &flds, got.fild, one.mess)) clsh = true; }
try wk.out.fildNull(bund); for (flds.items) |fff| try wk.out.fildPut(bund, fff.name, fff.valu, fff.mess); var warn = try warnAdd(wk.allo, try wk.out.bundWarn(wk.allo, bund), "edit"); if (clsh) warn = try warnAdd(wk.allo, warn, "fild"); try wk.out.bundText(bund, text.items, warn); }
pub fn editDo(wk: *wr.Work, key: ob.Key, mess: []const u8, rowi: i64, recl: bool) !Done { const memb = try wk.out.membOf(wk.allo, key, mess) orelse return .none; try wk.out.membRow(key, mess, rowi, recl); const text = !std.mem.eql(u8, memb.kind, "medi"); if (recl) { if (text) try remerge(wk, key, memb.bund); try wk.out.bundRecl(memb.bund); return .recl; } if (!text) return .none; try remerge(wk, key, memb.bund); return .edit; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
