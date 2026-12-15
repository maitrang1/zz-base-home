// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Our DB access for cove: the products that can get a cover photo, a product's photo rows, its one cover row (hash, Zalo URL, the photo set it was picked from, why, pinned by hand or not), and the write of that row
// Flo: candList (redy or live, newest post first) > photoList (oldest photo first) > coveOf > covePut (one row per product, replaced on a new pick)
// I/O: our SQLite file (st-prod-sqli Out) > rows; arena-owned text out; a cover row is never deleted
// ===================================================================
const std = @import("std"); const ob = @import("st-prod-sqli.zig"); const sq = @import("st-stor-sqli.zig");
pub const Cand = struct { priv: []const u8, publ: []const u8 };
pub const Photo = struct { hash: []const u8, file: []const u8, urlz: []const u8 };
pub const Cove = struct { hash: []const u8 = "", urlz: []const u8 = "", setz: []const u8 = "", whyz: []const u8 = "", pinz: bool = false, time_made: i64 = 0 };
const SQ = .{ .cand = "SELECT prod_priv, prod_publ FROM prod WHERE stat IN ('redy','live') AND (?1='' OR prod_priv=?1 OR prod_publ=?1) ORDER BY time_last DESC, prod_priv;", .one = "SELECT prod_priv, prod_publ FROM prod WHERE stat<>'mrgd' AND (prod_priv=?1 OR prod_publ=?1);", .phot = "SELECT hash, file, urlz FROM medi WHERE prod_priv=?1 ORDER BY time_sent, hash;", .last = "SELECT hash, urlz, setz, whyz, pinz, time_made FROM cove WHERE prod_priv=?1;",
.put = "INSERT INTO cove VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9) ON CONFLICT(prod_priv) DO UPDATE SET hash=?2, urlz=?3, setz=?4, whyz=?5, pinz=?6, chai_used=?7, cost_micr=?8, time_made=?9;", .cntz = "SELECT COUNT(*) FROM cove WHERE hash<>'';" };
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
fn candRows(out: *ob.Out, allo: std.mem.Allocator, sqlz: [:0]const u8, code: []const u8) ![]Cand { var stm = try out.db.prep(sqlz); defer stm.fini(); try stm.bindText(1, code); var outp: std.ArrayList(Cand) = .empty; while (try stm.step()) try outp.append(allo, .{ .priv = try dupe(allo, &stm, 0), .publ = try dupe(allo, &stm, 1) }); return outp.items; }
pub fn candList(out: *ob.Out, allo: std.mem.Allocator, code: []const u8) ![]Cand { return candRows(out, allo, SQ.cand, code); }
pub fn oneOf(out: *ob.Out, allo: std.mem.Allocator, code: []const u8) !?Cand { const list = try candRows(out, allo, SQ.one, code); return if (list.len == 0) null else list[0]; }
pub fn photoList(out: *ob.Out, allo: std.mem.Allocator, priv: []const u8) ![]Photo { var stm = try out.db.prep(SQ.phot); defer stm.fini(); try stm.bindText(1, priv); var outp: std.ArrayList(Photo) = .empty; while (try stm.step()) try outp.append(allo, .{ .hash = try dupe(allo, &stm, 0), .file = try dupe(allo, &stm, 1), .urlz = try dupe(allo, &stm, 2) }); return outp.items; }
pub fn coveOf(out: *ob.Out, allo: std.mem.Allocator, priv: []const u8) !?Cove { var stm = try out.db.prep(SQ.last); defer stm.fini(); try stm.bindText(1, priv); if (!try stm.step()) return null; return .{ .hash = try dupe(allo, &stm, 0), .urlz = try dupe(allo, &stm, 1), .setz = try dupe(allo, &stm, 2), .whyz = try dupe(allo, &stm, 3), .pinz = stm.colInt(4) != 0, .time_made = stm.colInt(5) }; }
pub fn covePut(out: *ob.Out, priv: []const u8, row: Cove, tool: []const u8, cost_u: u64, nowz: i64) !void { try out.run(SQ.put, .{ priv, row.hash, row.urlz, row.setz, row.whyz, row.pinz, tool, @as(i64, @intCast(@min(cost_u, 1 << 40))), nowz }); }
pub fn cntzAll(db: *sq.Db) !i64 { var stm = try db.prep(SQ.cntz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
