// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Saved AI and hand-edit rows, plus each car's form facts
// Flo: table aire (one row per product, channel, kind ai|edit) and table form (one row per product) > load > upsert only on change
// I/O: our DB (schema 4+) > rows; an older or missing DB reads as empty
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
pub const Seen = struct { inkey: []const u8 = "", base: []const u8 = "", titl: []const u8 = "", capt: []const u8 = "" };
pub const Form = struct { priv: []const u8 = "", publ: []const u8 = "", bran: []const u8 = "", modl: []const u8 = "", gear: []const u8 = "", fuel: []const u8 = "", body: []const u8 = "" };
pub const Map = std.StringHashMapUnmanaged(Seen);
const SQ = .{ .call = "SELECT prod_priv, chan, kind, inkey, base, titl, capt FROM aire;", .aput = "INSERT INTO aire VALUES(?1,?2,?3,?4,?5,?6,?7,?8) ON CONFLICT(prod_priv, chan, kind) DO UPDATE SET inkey=?4, base=?5, titl=?6, capt=?7, time_made=?8;",
.fput = "INSERT INTO form VALUES(?1,?2,?3,?4,?5,?6,?7,?8) ON CONFLICT(prod_priv) DO UPDATE SET prod_publ=?2, bran=?3, modl=?4, gear=?5, fuel=?6, body=?7, time_updt=?8 WHERE prod_publ<>?2 OR bran<>?3 OR modl<>?4 OR gear<>?5 OR fuel<>?6 OR body<>?7;" };
pub fn keyOf(allo: std.mem.Allocator, priv: []const u8, chan: []const u8, kind: []const u8) ![]const u8 { return std.fmt.allocPrint(allo, "{s}|{s}|{s}", .{ priv, chan, kind }); }
pub fn load(allo: std.mem.Allocator, dbzz: *sq.Db) !Map { var outp: Map = .empty; var stm = dbzz.prep(SQ.call) catch return outp; defer stm.fini(); while (try stm.step()) { const keyz = try keyOf(allo, stm.colText(0), stm.colText(1), stm.colText(2)); try outp.put(allo, keyz, .{ .inkey = try allo.dupe(u8, stm.colText(3)), .base = try allo.dupe(u8, stm.colText(4)), .titl = try allo.dupe(u8, stm.colText(5)), .capt = try allo.dupe(u8, stm.colText(6)) }); } return outp; }
pub fn loadRo(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8) !Map { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return .empty; var dbzz = sq.Db.openRo(path) catch return error.OutSchema; defer dbzz.close(); return load(allo, &dbzz); }
pub fn put(dbzz: *sq.Db, priv: []const u8, chan: []const u8, kind: []const u8, seen: Seen, nowz: i64) !void { var stm = try dbzz.prep(SQ.aput); defer stm.fini(); for ([_][]const u8{ priv, chan, kind, seen.inkey, seen.base, seen.titl, seen.capt }, 1..) |text, at| try stm.bindText(@intCast(at), text); try stm.bindInt(8, nowz); _ = try stm.step(); }
pub fn formPut(dbzz: *sq.Db, form: Form, nowz: i64) !void { var stm = try dbzz.prep(SQ.fput); defer stm.fini(); for ([_][]const u8{ form.priv, form.publ, form.bran, form.modl, form.gear, form.fuel, form.body }, 1..) |text, at| try stm.bindText(@intCast(at), text); try stm.bindInt(8, nowz); _ = try stm.step(); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
