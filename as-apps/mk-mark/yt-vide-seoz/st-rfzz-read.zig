// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the pr-prod-rank DB (read-only): the picked products, best slot first (view pick_fina)
// Flo: file there? > open read-only > shape check > rows
// I/O: DB path > Pick rows (arena owned); empty when the file is missing; RfSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
pub const Pick = struct { priv: []const u8, code: []const u8, name: []const u8 };
const SQ = .{ .shap = "SELECT prod_priv, prod_publ, name, dayz, slot, scor FROM pick_fina LIMIT 0;", .list = "SELECT prod_priv, prod_publ, name FROM pick_fina ORDER BY dayz, slot, scor DESC, prod_priv;" };
pub fn pickList(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8) ![]const Pick { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return &.{}; var db = sq.Db.openRo(path) catch return error.RfSchema; defer db.close(); { var stm = db.prep(SQ.shap) catch return error.RfSchema; stm.fini(); } var stm = try db.prep(SQ.list); defer stm.fini(); var outp: std.ArrayList(Pick) = .empty; while (try stm.step()) try outp.append(allo, .{ .priv = try allo.dupe(u8, stm.colText(0)), .code = try allo.dupe(u8, stm.colText(1)), .name = try allo.dupe(u8, stm.colText(2)) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
