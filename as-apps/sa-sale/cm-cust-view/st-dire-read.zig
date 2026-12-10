// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read-only access to the pn-part-dire directory: every partner not deleted (public id, name, phone, status)
// Flo: file check > open read-only > table part with the needed columns > rows
// I/O: data.db (caller path) > Part rows (arena owned); NoDire when missing, DireSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
pub const Part = struct { pubi: []const u8, name: []const u8, phon: []const u8, stat: []const u8 };
const SQ = "SELECT pubi, name, phon, stat FROM part WHERE stat != 'deleted' ORDER BY keyz;";
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
pub fn partList(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8) ![]const Part { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return error.NoDire; var db = sq.Db.openRo(path) catch return error.NoDire; defer db.close(); var stm = db.prep(SQ) catch return error.DireSchema; defer stm.fini(); var outp: std.ArrayList(Part) = .empty; while (try stm.step()) try outp.append(allo, .{ .pubi = try dupe(allo, &stm, 0), .name = try dupe(allo, &stm, 1), .phon = try dupe(allo, &stm, 2), .stat = try dupe(allo, &stm, 3) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
