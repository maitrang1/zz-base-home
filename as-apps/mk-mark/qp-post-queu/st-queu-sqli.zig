// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Our DB: open (migrate, niche check), load items, save an item with its status event, meta, read-outs for stat, list, show; rows are never deleted
// Flo: open (newer schema or another niche = OutSchema) > migr STEP > begin > load > save (item + event when the status moves) > commit or rollback
// I/O: our SQLite file (or :memory: for a dry-run with no DB yet) > rows; arena-owned text out
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-queu-schm.zig");
pub const STEP = schm.STEP;
pub const Item = struct { priv: []const u8, chan: []const u8, publ: []const u8 = "", vers: i64 = 0, sorc: []const u8 = "rule", stat: []const u8 = "new", whyz: []const u8 = "", titl: []const u8 = "", capt: []const u8 = "", scri: []const u8 = "", fina: []const u8 = "", ap_iden: []const u8 = "", slot: i64 = 0, made: i64 = 0, updt: i64 = 0 };
pub const STAT = [_][]const u8{ "new", "bloc", "askd", "redy", "slot", "sent", "fail", "expd", "drop" };
pub const Brief = struct { cntz: [STAT.len]i64 = @splat(0), evnt: i64 = 0, next: i64 = 0 };
const COLS = "prod_priv, chan, prod_publ, vers, sorc, stat, whyz, titl, capt, scri, fina, ap_iden, slot, time_made, time_updt";
const SQ = .{ .iall = "SELECT " ++ COLS ++ " FROM item ORDER BY time_updt, prod_priv, chan;", .iput = "INSERT INTO item VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9,?10,?11,?12,?13,?14,?15) ON CONFLICT(prod_priv, chan) DO UPDATE SET prod_publ=?3, vers=?4, sorc=?5, stat=?6, whyz=?7, titl=?8, capt=?9, scri=?10, fina=?11, ap_iden=?12, slot=?13, time_updt=?15;", .eadd = "INSERT INTO evnt(kind, prod_priv, prod_publ, chan, vers, whyz, time_made) VALUES(?,?,?,?,?,?,?);", .mget = "SELECT valu FROM metz WHERE keyz=?;", .mset = "INSERT INTO metz VALUES(?,?) ON CONFLICT(keyz) DO UPDATE SET valu=excluded.valu;",
.cnts = "SELECT stat, COUNT(*) FROM item GROUP BY stat;", .ecnt = "SELECT COUNT(*), (SELECT COALESCE(MIN(slot), 0) FROM item WHERE stat='slot') FROM evnt;", .list = "SELECT " ++ COLS ++ " FROM item WHERE (?1='' OR stat=?1) AND (?2='' OR chan=?2) ORDER BY CASE WHEN slot > 0 THEN slot ELSE time_updt END, prod_publ, chan LIMIT ?3;", .show = "SELECT " ++ COLS ++ " FROM item WHERE REPLACE(REPLACE(UPPER(prod_publ),'_',''),'-','')=?1 AND (?2='' OR chan=?2) ORDER BY chan;" };
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
fn bindAll(stm: *sq.Stmt, args: anytype) !void { inline for (args, 0..) |one, ix| { const T = @TypeOf(one); const at: c_int = ix + 1; if (comptime isText(T)) { try stm.bindText(at, one); } else try stm.bindInt(at, @intCast(one)); } }
fn isText(comptime T: type) bool { return switch (@typeInfo(T)) { .pointer => true, else => false }; }
fn itemOf(allo: std.mem.Allocator, stm: *sq.Stmt) !Item { return .{ .priv = try dupe(allo, stm, 0), .chan = try dupe(allo, stm, 1), .publ = try dupe(allo, stm, 2), .vers = stm.colInt(3), .sorc = try dupe(allo, stm, 4), .stat = try dupe(allo, stm, 5), .whyz = try dupe(allo, stm, 6), .titl = try dupe(allo, stm, 7), .capt = try dupe(allo, stm, 8), .scri = try dupe(allo, stm, 9), .fina = try dupe(allo, stm, 10), .ap_iden = try dupe(allo, stm, 11), .slot = stm.colInt(12), .made = stm.colInt(13), .updt = stm.colInt(14) }; }
pub fn keyOf(allo: std.mem.Allocator, priv: []const u8, chan: []const u8) ![]const u8 { return std.fmt.allocPrint(allo, "{s}|{s}", .{ priv, chan }); }
pub fn statOk(stat: []const u8) bool { for (STAT) |one| { if (std.mem.eql(u8, one, stat)) return true; } return false; }
pub const Out = struct { db: sq.Db,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8, nich: []const u8) !Out { var db = sq.Db.open(path) catch return error.OutSchema; errdefer db.close(); const verz = db.verGet() catch return error.OutSchema; if (verz > STEP.len) return error.OutSchema; db.migr(allo, &STEP) catch return error.OutSchema; var self: Out = .{ .db = db }; const prof = try self.metaGet(allo, "prof"); if (prof.len == 0) { try self.metaSet("prof", nich); } else if (!std.mem.eql(u8, prof, nich)) return error.OutSchema; return self; }
pub fn close(self: *Out) void { self.db.close(); }
pub fn begin(self: *Out) !void { try self.db.exec("BEGIN IMMEDIATE;"); }
pub fn commit(self: *Out) !void { try self.db.exec("COMMIT;"); }
pub fn rollback(self: *Out) void { self.db.exec("ROLLBACK;") catch {}; }
pub fn loadAll(self: *Out, allo: std.mem.Allocator) !std.StringArrayHashMapUnmanaged(Item) { var stm = try self.db.prep(SQ.iall); defer stm.fini(); var outp: std.StringArrayHashMapUnmanaged(Item) = .empty; while (try stm.step()) { const one = try itemOf(allo, &stm); try outp.put(allo, try keyOf(allo, one.priv, one.chan), one); } return outp; }
// saves the item; a status move (or a new version) also writes one event
pub fn save(self: *Out, item: Item, evnt: bool) !void { var stm = try self.db.prep(SQ.iput); defer stm.fini(); try bindAll(&stm, .{ item.priv, item.chan, item.publ, item.vers, item.sorc, item.stat, item.whyz, item.titl, item.capt, item.scri, item.fina, item.ap_iden, item.slot, item.made, item.updt }); _ = try stm.step(); if (!evnt) return; var evs = try self.db.prep(SQ.eadd); defer evs.fini(); try bindAll(&evs, .{ item.stat, item.priv, item.publ, item.chan, item.vers, item.whyz, item.updt }); _ = try evs.step(); }
pub fn metaGet(self: *Out, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.db.prep(SQ.mget); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return dupe(allo, &stm, 0); }
pub fn metaSet(self: *Out, keyz: []const u8, valu: []const u8) !void { var stm = try self.db.prep(SQ.mset); defer stm.fini(); try bindAll(&stm, .{ keyz, valu }); _ = try stm.step(); } };
fn roOpen(path: [:0]const u8) !sq.Db { return sq.Db.openRo(path) catch error.OutSchema; }
pub fn briefOf(path: [:0]const u8) !Brief { var db = try roOpen(path); defer db.close(); var outp: Brief = .{}; var stm = db.prep(SQ.cnts) catch return error.OutSchema; defer stm.fini(); while (try stm.step()) { for (STAT, 0..) |one, indx| { if (std.mem.eql(u8, one, stm.colText(0))) outp.cntz[indx] = stm.colInt(1); } } var ecn = db.prep(SQ.ecnt) catch return error.OutSchema; defer ecn.fini(); if (try ecn.step()) { outp.evnt = ecn.colInt(0); outp.next = ecn.colInt(1); } return outp; }
pub fn listOf(allo: std.mem.Allocator, path: [:0]const u8, stat: []const u8, chan: []const u8, maxz: u32) ![]const Item { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.list) catch return error.OutSchema; defer stm.fini(); try bindAll(&stm, .{ stat, chan, maxz }); var outp: std.ArrayList(Item) = .empty; while (try stm.step()) try outp.append(allo, try itemOf(allo, &stm)); return outp.items; }
// code typed any way: case, _ and - ignored
pub fn normCode(allo: std.mem.Allocator, code: []const u8) ![]const u8 { var norm: std.ArrayList(u8) = .empty; for (code) |chr| { if (std.ascii.isAlphanumeric(chr)) try norm.append(allo, std.ascii.toUpper(chr)); } return norm.items; }
pub fn showOf(allo: std.mem.Allocator, path: [:0]const u8, code: []const u8, chan: []const u8) ![]const Item { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.show) catch return error.OutSchema; defer stm.fini(); try bindAll(&stm, .{ try normCode(allo, code), chan }); var outp: std.ArrayList(Item) = .empty; while (try stm.step()) try outp.append(allo, try itemOf(allo, &stm)); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
