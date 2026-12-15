// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: cars storage: which car went out, the ready cars with their text in rank order, and the saved photos of one car
// Flo: ledger rows per car code > ready codes and text by rank, or one code (pd-prod-data sale_fina, read-only) > pool bundles of a code > newest bundle's photos (mb, read-only)
// I/O: DB paths (caller) > state, photo paths (arena owned); only the ledger is written
// ===================================================================
const std = @import("std"); const sqli = @import("st-post-sqli.zig");
const SCHE = [_][:0]const u8{"CREATE TABLE car(code TEXT PRIMARY KEY, state TEXT NOT NULL CHECK(state IN ('on','base','photos','sent','unsure','lost')), timz INTEGER NOT NULL);"};
const CF = .{ .sync = "FULL" };
pub const State = enum { new, on, base, photos, sent, unsure, lost };
pub const Ledg = struct { dbzz: sqli.Dbzz,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8, busy: u32) !Ledg { var dbzz = try sqli.Dbzz.open(path, false, busy, CF.sync); errdefer dbzz.close(); try dbzz.migr(allo, &SCHE); return .{ .dbzz = dbzz }; }
pub fn read(path: [:0]const u8, busy: u32) !Ledg { return .{ .dbzz = try sqli.Dbzz.open(path, true, busy, CF.sync) }; }
pub fn close(self: *Ledg) void { self.dbzz.close(); }
pub fn get(self: *Ledg, code: []const u8) !State { var stm = try self.dbzz.prep("SELECT state FROM car WHERE code=?;"); defer stm.fini(); try stm.bindText(1, code); if (!try stm.step()) return .new; return std.meta.stringToEnum(State, stm.colzText(0)) orelse error.SqliStep; }
pub fn set(self: *Ledg, code: []const u8, state: State, timz: i64) !void { var stm = try self.dbzz.prep("INSERT INTO car(code,state,timz) VALUES(?,?,?) ON CONFLICT(code) DO UPDATE SET state=excluded.state, timz=excluded.timz;"); defer stm.fini(); try stm.bindText(1, code); try stm.bindText(2, @tagName(state)); try stm.bindIntz(3, timz); _ = try stm.step(); }
pub fn unsure(self: *Ledg, allo: std.mem.Allocator) !?[]const u8 { var stm = try self.dbzz.prep("SELECT code FROM car WHERE state='unsure' ORDER BY timz LIMIT 1;"); defer stm.fini(); if (!try stm.step()) return null; return try allo.dupe(u8, stm.colzText(0)); } };
pub const Row = struct { code: []const u8, text: []const u8 };
fn rowOf(allo: std.mem.Allocator, stm: *sqli.Stmt) !Row { return .{ .code = try allo.dupe(u8, stm.colzText(0)), .text = try allo.dupe(u8, stm.colzText(1)) }; }
pub fn ranked(allo: std.mem.Allocator, dbin: [:0]const u8, busy: u32) !?[]const Row { var join = sqli.Dbzz.open(dbin, true, busy, CF.sync) catch return error.NoSource; defer join.close(); if ((join.pragGet("SELECT COUNT(*) FROM pragma_table_info('sale_fina') WHERE name='redy';") catch return error.NoSource) == 0) return null;
var stm = join.prep("SELECT prod_publ, COALESCE(NULLIF(capt,''), titl, '') FROM sale_fina WHERE redy=1 ORDER BY rank IS NULL, rank, prod_publ;") catch return error.NoSource; defer stm.fini(); var outp: std.ArrayList(Row) = .empty; while (try stm.step()) try outp.append(allo, try rowOf(allo, &stm)); return outp.items; }
pub fn one(allo: std.mem.Allocator, dbin: [:0]const u8, busy: u32, code: []const u8) !?Row { var join = sqli.Dbzz.open(dbin, true, busy, CF.sync) catch return error.NoSource; defer join.close(); var stm = join.prep("SELECT prod_publ, COALESCE(NULLIF(capt,''), titl, '') FROM sale_fina WHERE prod_publ=?;") catch return error.NoSource; defer stm.fini(); try stm.bindText(1, code); if (!try stm.step()) return null; return try rowOf(allo, &stm); }
pub const Kind = enum { ready, wait, lost, none };
pub const Phot = struct { kind: Kind, paths: []const []const u8 = &.{} };
// newest bundle of the car that has photos: all saved = ready, some not yet = wait, saved then deleted = lost
pub fn photos(allo: std.mem.Allocator, iozz: std.Io, dbin: [:0]const u8, mbdb: [:0]const u8, mbdir: []const u8, code: []const u8, busy: u32) !Phot { var join = sqli.Dbzz.open(dbin, true, busy, CF.sync) catch return error.NoSource; defer join.close(); var mb = sqli.Dbzz.open(mbdb, true, busy, CF.sync) catch return error.NoSource; defer mb.close();
var bunds = join.prep("SELECT s.bund_iden FROM pm_prod p JOIN pm_sigh s ON s.prod_priv=p.prod_priv WHERE p.prod_publ=? ORDER BY s.time_last DESC;") catch return error.NoSource; defer bunds.fini(); try bunds.bindText(1, code);
while (try bunds.step()) { var rows = mb.prep("SELECT stat, file, time_dele FROM medi WHERE bund_iden=? AND kind='phot' AND memb=1 ORDER BY time_sent, mess_iden, seqn;") catch return error.NoSource; defer rows.fini(); try rows.bindText(1, bunds.colzText(0)); var paths: std.ArrayList([]const u8) = .empty; var any = false; var wait = false; var lost = false; while (try rows.step()) { any = true; const stat = rows.colzText(0); if (std.mem.eql(u8, stat, "gone")) continue; if (rows.colzIntz(2) > 0) { lost = true; continue; } if (!std.mem.eql(u8, stat, "done") or rows.colzText(1).len == 0) { wait = true; continue; } const path = try std.fs.path.join(allo, &.{ mbdir, rows.colzText(1) }); _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch { lost = true; continue; }; try paths.append(allo, path); }
if (!any) continue; if (wait) return .{ .kind = .wait }; if (lost) return .{ .kind = .lost }; if (paths.items.len > 0) return .{ .kind = .ready, .paths = paths.items }; }
return .{ .kind = .none }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
