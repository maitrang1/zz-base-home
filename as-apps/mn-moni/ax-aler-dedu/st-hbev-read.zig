// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read-only access to the hb-apps-stat board events (evnt after a row id), with a profile check
// Flo: open read-only > metz.prof = hb-apps-stat > SELECT evnt WHERE rowi > cursor ORDER BY rowi
// I/O: hb-apps-stat.db (never written) > []Ev; NoBoard when missing, BoardSchema when not hb's
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
const CF = .{ .prof = "hb-apps-stat", .maxz = 10_000 };
pub const Ev = struct { rowi: i64, kind: []const u8, name: []const u8, stat: []const u8, note: []const u8, made: i64 };
const SQ = .{ .prof = "SELECT valu FROM metz WHERE keyz='prof';", .list = "SELECT rowi, kind, name, stat, note, time_made FROM evnt WHERE rowi > ?1 ORDER BY rowi LIMIT ?2;" };
pub fn hbOpen(iozz: std.Io, path: [:0]const u8) !sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return error.NoBoard; var db = sq.Db.openRo(path) catch return error.BoardSchema; errdefer db.close(); var stm = db.prep(SQ.prof) catch return error.BoardSchema; defer stm.fini(); if (!(stm.step() catch return error.BoardSchema) or !std.mem.eql(u8, stm.colText(0), CF.prof)) return error.BoardSchema; return db; }
pub fn evList(allo: std.mem.Allocator, db: *sq.Db, after: i64) ![]const Ev { var stm = db.prep(SQ.list) catch return error.BoardSchema; defer stm.fini(); try stm.bindInt(1, after); try stm.bindInt(2, CF.maxz); var outp: std.ArrayList(Ev) = .empty; while (try stm.step()) try outp.append(allo, .{ .rowi = stm.colInt(0), .kind = try allo.dupe(u8, stm.colText(1)), .name = try allo.dupe(u8, stm.colText(2)), .stat = try allo.dupe(u8, stm.colText(3)), .note = try allo.dupe(u8, stm.colText(4)), .made = stm.colInt(5) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
