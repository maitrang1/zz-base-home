// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read one pq-prod-queu DB (read-only): status changes in a week per channel + kind, and the queue now per channel + status
// Flo: file there? > open read-only > shape check (item + evnt columns) > grouped counts
// I/O: DB path + week edges > Cnt rows (arena owned); null when the file is missing; PqSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
// chan = channel (fbmp, ...), kind = new status (week) or current status (now), numz = how many
pub const Cnt = struct { chan: []const u8, kind: []const u8, numz: i64 };
const SQ = .{ .shap = "SELECT chan, kind, time_made FROM evnt LIMIT 0;", .shp2 = "SELECT chan, stat FROM item LIMIT 0;", .week = "SELECT chan, kind, COUNT(*) FROM evnt WHERE time_made >= ?1 AND time_made < ?2 GROUP BY chan, kind ORDER BY chan, kind;", .nowz = "SELECT chan, stat, COUNT(*) FROM item GROUP BY chan, stat ORDER BY chan, stat;" };
pub fn pqOpen(iozz: std.Io, path: [:0]const u8) !?sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return null; var db = sq.Db.openRo(path) catch return error.PqSchema; errdefer db.close(); inline for (.{ SQ.shap, SQ.shp2 }) |sqlz| { var stm = db.prep(sqlz) catch return error.PqSchema; stm.fini(); } return db; }
fn rows(allo: std.mem.Allocator, stm: *sq.Stmt) ![]const Cnt { var outp: std.ArrayList(Cnt) = .empty; while (try stm.step()) try outp.append(allo, .{ .chan = try allo.dupe(u8, stm.colText(0)), .kind = try allo.dupe(u8, stm.colText(1)), .numz = stm.colInt(2) }); return outp.items; }
pub fn qpWeek(allo: std.mem.Allocator, db: *sq.Db, from: i64, toto: i64) ![]const Cnt { var stm = db.prep(SQ.week) catch return error.PqSchema; defer stm.fini(); try stm.bindInt(1, from); try stm.bindInt(2, toto); return rows(allo, &stm); }
pub fn qpNow(allo: std.mem.Allocator, db: *sq.Db) ![]const Cnt { var stm = db.prep(SQ.nowz) catch return error.PqSchema; defer stm.fini(); return rows(allo, &stm); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
