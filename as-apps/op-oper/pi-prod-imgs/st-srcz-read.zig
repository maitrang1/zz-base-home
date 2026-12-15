// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the joined DB of pd-prod-data (read-only): cars, their photos on disk, the spec sheet brands and models (the closed list)
// Flo: file there? > open read-only > shape check (prepare) > rows
// I/O: DB path > Car / Phot / Spec rows (arena owned); NoData when the file is missing, DataSchema when a table or column is not there
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
pub const Car = struct { priv: []const u8, publ: []const u8, stat: []const u8, bran: []const u8, modl: []const u8 };
pub const Phot = struct { priv: []const u8, hash: []const u8, path: []const u8 };
pub const Spec = struct { bran: []const u8, modl: []const u8 };
const SQ = .{ .car = "SELECT prod_priv, prod_publ, stat, bran, modl FROM prod_full ORDER BY time_last DESC, prod_publ;", .pho = "SELECT prod_priv, hash, path FROM prod_medi WHERE here = 1 AND path <> '' ORDER BY prod_priv, time_sent, hash;", .spe = "SELECT DISTINCT bran, modl FROM pt_spec WHERE here = 1 AND bran <> '' AND modl <> '' ORDER BY bran, modl;" };
pub fn dbRo(iozz: std.Io, path: [:0]const u8) !sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return error.NoData; return sq.Db.openRo(path) catch return error.DataSchema; }
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, indx: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(indx)); }
pub fn carList(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8) ![]const Car { var db = try dbRo(iozz, path); defer db.close(); var stm = db.prep(SQ.car) catch return error.DataSchema; defer stm.fini(); var outp: std.ArrayList(Car) = .empty; while (try stm.step()) try outp.append(allo, .{ .priv = try dupe(allo, &stm, 0), .publ = try dupe(allo, &stm, 1), .stat = try dupe(allo, &stm, 2), .bran = try dupe(allo, &stm, 3), .modl = try dupe(allo, &stm, 4) }); return outp.items; }
pub fn photList(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8) ![]const Phot { var db = try dbRo(iozz, path); defer db.close(); var stm = db.prep(SQ.pho) catch return error.DataSchema; defer stm.fini(); var outp: std.ArrayList(Phot) = .empty; while (try stm.step()) try outp.append(allo, .{ .priv = try dupe(allo, &stm, 0), .hash = try dupe(allo, &stm, 1), .path = try dupe(allo, &stm, 2) }); return outp.items; }
pub fn specList(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8) ![]const Spec { var db = try dbRo(iozz, path); defer db.close(); var stm = db.prep(SQ.spe) catch return error.DataSchema; defer stm.fini(); var outp: std.ArrayList(Spec) = .empty; while (try stm.step()) try outp.append(allo, .{ .bran = try dupe(allo, &stm, 0), .modl = try dupe(allo, &stm, 1) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
