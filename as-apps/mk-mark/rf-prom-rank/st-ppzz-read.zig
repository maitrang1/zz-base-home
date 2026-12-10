// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the pp-post-send ledger (read-only): products live on Marketplace = sent on shor, with the time of the latest post
// Flo: file there? > open read-only > shape check > one row per product
// I/O: DB path > Live rows (arena owned); empty when the file is missing; PpSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
pub const Live = struct { priv: []const u8, sent: i64 };
const SQ = .{ .shap = "SELECT prod_priv, chan, stat, time_updt FROM send LIMIT 0;", .live = "SELECT prod_priv, MAX(time_updt) FROM send WHERE chan='shor' AND stat='sent' GROUP BY prod_priv ORDER BY prod_priv;" };
pub fn liveList(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8) ![]const Live { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return &.{}; var db = sq.Db.openRo(path) catch return error.PpSchema; defer db.close(); { var stm = db.prep(SQ.shap) catch return error.PpSchema; stm.fini(); } var stm = try db.prep(SQ.live); defer stm.fini(); var outp: std.ArrayList(Live) = .empty; while (try stm.step()) try outp.append(allo, .{ .priv = try allo.dupe(u8, stm.colText(0)), .sent = stm.colInt(1) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
