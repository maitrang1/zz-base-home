// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the fb-face-webs accounts (read-only): each <acct>/stat/fb-state.db → Marketplace listings made and sold in a week, live now, and actions in the week per kind
// Flo: list account folders with a state DB > open read-only > ledg + acts counts; a DB without them = a note, not an error
// I/O: acct folder + week edges > Acct rows (arena owned); a missing acct folder = none
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
const CF = .{ .stat = "stat", .file = "fb-state.db" };
pub const Kind = struct { kind: []const u8, numz: i64 };
// list = listings first posted in the week, sold = marked sold in the week, live = listings live now
pub const Acct = struct { acct: []const u8, list: i64 = 0, sold: i64 = 0, live: i64 = 0, acts: []const Kind = &.{}, note: []const u8 = "" };
const SQ = .{ .ledg = "SELECT COALESCE(SUM(pms >= ?1 AND pms < ?2), 0), COALESCE(SUM(st = 'sold' AND ums >= ?1 AND ums < ?2), 0), COALESCE(SUM(st = 'live'), 0) FROM ledg;", .acts = "SELECT kind, COUNT(*) FROM acts WHERE ts >= ?1 AND ts < ?2 GROUP BY kind ORDER BY kind;" };
fn byName(_: void, one: []const u8, two: []const u8) bool { return std.mem.lessThan(u8, one, two); }
// account names (sub-folders that hold stat/fb-state.db), sorted
pub fn acctList(allo: std.mem.Allocator, iozz: std.Io, fbac: []const u8) ![]const []const u8 { var dirz = std.Io.Dir.cwd().openDir(iozz, fbac, .{ .iterate = true }) catch return &.{}; defer dirz.close(iozz); var list: std.ArrayList([]const u8) = .empty; var iter = dirz.iterate(); while (try iter.next(iozz)) |ent| { if (ent.kind != .directory) continue; const path = try std.fs.path.join(allo, &.{ fbac, ent.name, CF.stat, CF.file }); _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch continue; try list.append(allo, try allo.dupe(u8, ent.name)); } std.mem.sort([]const u8, list.items, {}, byName); return list.items; }
pub fn acctWeek(allo: std.mem.Allocator, fbac: []const u8, acct: []const u8, from: i64, toto: i64) !Acct { var outp: Acct = .{ .acct = acct }; var db = sq.Db.openRo(try std.fs.path.joinZ(allo, &.{ fbac, acct, CF.stat, CF.file })) catch { outp.note = "state DB cannot be opened"; return outp; }; defer db.close();
var stm = db.prep(SQ.ledg) catch { outp.note = "no ledger table"; return outp; }; defer stm.fini(); try stm.bindInt(1, from); try stm.bindInt(2, toto); if (try stm.step()) { outp.list = stm.colInt(0); outp.sold = stm.colInt(1); outp.live = stm.colInt(2); }
var st2 = db.prep(SQ.acts) catch { outp.note = "no actions table"; return outp; }; defer st2.fini(); try st2.bindInt(1, from); try st2.bindInt(2, toto); var acts: std.ArrayList(Kind) = .empty; while (try st2.step()) try acts.append(allo, .{ .kind = try allo.dupe(u8, st2.colText(0)), .numz = st2.colInt(1) }); outp.acts = acts.items; return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
