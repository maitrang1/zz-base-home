// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Chat events and per-chat wait state: insert once per event id, rebuild the wait, walk for reports
// Flo: insert event > rebuild chat (last stopping reply > first customer message after it = wait start) > list waiting chats > walk events in time order
// I/O: Dbzz + values (caller) > Even, Chat rows (arena owned), counts, a row walker
// ===================================================================
const std = @import("std"); const sqli = @import("st-tick-sqli.zig");
pub const Even = struct { seqz: i64, evid: []const u8, chan: []const u8, cidz: []const u8, kind: []const u8, whoz: []const u8, timz: i64, runz: []const u8, cret: i64 };
pub const Chat = struct { chan: []const u8, cidz: []const u8, wait: i64 };
const SELC = "SELECT seqz,evid,chan,cidz,kind,whoz,timz,runz,cret FROM even ";
fn rowzRead(allo: std.mem.Allocator, stmt: *sqli.Stmt) !Even { return .{ .seqz = stmt.colzIntz(0), .evid = try allo.dupe(u8, stmt.colzText(1)), .chan = try allo.dupe(u8, stmt.colzText(2)), .cidz = try allo.dupe(u8, stmt.colzText(3)), .kind = try allo.dupe(u8, stmt.colzText(4)), .whoz = try allo.dupe(u8, stmt.colzText(5)), .timz = stmt.colzIntz(6), .runz = try allo.dupe(u8, stmt.colzText(7)), .cret = stmt.colzIntz(8) }; }
pub fn findEvid(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, evid: []const u8) !?Even { var stmt = try dbzz.prep(SELC ++ "WHERE evid=?1;"); defer stmt.fini(); try stmt.bindText(1, evid); if (!try stmt.step()) return null; return try rowzRead(allo, &stmt); }
pub fn insert(dbzz: *sqli.Dbzz, even: Even) !void { var stmt = try dbzz.prep("INSERT INTO even(evid,chan,cidz,kind,whoz,timz,runz,cret) VALUES(?1,?2,?3,?4,?5,?6,?7,?8);"); defer stmt.fini(); try stmt.bindText(1, even.evid); try stmt.bindText(2, even.chan); try stmt.bindText(3, even.cidz); try stmt.bindText(4, even.kind); try stmt.bindText(5, even.whoz); try stmt.bindIntz(6, even.timz); try stmt.bindText(7, even.runz); try stmt.bindIntz(8, even.cret); _ = try stmt.step(); }
fn oneIntz(dbzz: *sqli.Dbzz, sqlz: [:0]const u8, chan: []const u8, cidz: []const u8, valu: i64) !i64 { var stmt = try dbzz.prep(sqlz); defer stmt.fini(); try stmt.bindText(1, chan); try stmt.bindText(2, cidz); try stmt.bindIntz(3, valu); _ = try stmt.step(); return stmt.colzIntz(0); }
pub fn chatSync(dbzz: *sqli.Dbzz, chan: []const u8, cidz: []const u8, bott: bool) !void { const stop = try oneIntz(dbzz, "SELECT COALESCE(MAX(timz),0) FROM even WHERE chan=?1 AND cidz=?2 AND (kind='done' OR (kind='out' AND (?3=1 OR whoz<>'bot')));", chan, cidz, @intFromBool(bott)); const wait = try oneIntz(dbzz, "SELECT COALESCE(MIN(timz),0) FROM even WHERE chan=?1 AND cidz=?2 AND kind='in' AND timz>?3;", chan, cidz, stop); var stmt = try dbzz.prep("INSERT INTO chat(chan,cidz,wait) VALUES(?1,?2,?3) ON CONFLICT(chan,cidz) DO UPDATE SET wait=excluded.wait;"); defer stmt.fini(); try stmt.bindText(1, chan); try stmt.bindText(2, cidz); try stmt.bindIntz(3, wait); _ = try stmt.step(); }
fn chatRead(allo: std.mem.Allocator, stmt: *sqli.Stmt) !Chat { return .{ .chan = try allo.dupe(u8, stmt.colzText(0)), .cidz = try allo.dupe(u8, stmt.colzText(1)), .wait = stmt.colzIntz(2) }; }
pub fn chatGet(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, chan: []const u8, cidz: []const u8) !?Chat { var stmt = try dbzz.prep("SELECT chan,cidz,wait FROM chat WHERE chan=?1 AND cidz=?2;"); defer stmt.fini(); try stmt.bindText(1, chan); try stmt.bindText(2, cidz); if (!try stmt.step()) return null; return try chatRead(allo, &stmt); }
pub fn waitList(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, chan: []const u8, limz: i64) ![]Chat { var stmt = try dbzz.prep("SELECT chan,cidz,wait FROM chat WHERE wait>0 AND (?1='' OR chan=?1) ORDER BY wait,chan,cidz LIMIT ?2;"); defer stmt.fini(); try stmt.bindText(1, chan); try stmt.bindIntz(2, limz); var outp: std.ArrayList(Chat) = .empty; while (try stmt.step()) try outp.append(allo, try chatRead(allo, &stmt)); return outp.items; }
pub fn countEven(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM even;"); }
pub fn countChat(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM chat;"); }
pub fn countWait(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM chat WHERE wait>0;"); }
pub const Step = struct { chan: []const u8, cidz: []const u8, kind: []const u8, whoz: []const u8, timz: i64 };
pub const Walk = struct { stmt: sqli.Stmt,
pub fn next(self: *Walk) !?Step { if (!try self.stmt.step()) return null; return .{ .chan = self.stmt.colzText(0), .cidz = self.stmt.colzText(1), .kind = self.stmt.colzText(2), .whoz = self.stmt.colzText(3), .timz = self.stmt.colzIntz(4) }; }
pub fn fini(self: *Walk) void { self.stmt.fini(); } };
pub fn walkFrom(dbzz: *sqli.Dbzz, chan: []const u8, from: i64) !Walk { var stmt = try dbzz.prep("SELECT chan,cidz,kind,whoz,timz FROM even WHERE timz>=?1 AND (?2='' OR chan=?2) ORDER BY chan,cidz,timz,seqz;"); errdefer stmt.fini(); try stmt.bindIntz(1, from); try stmt.bindText(2, chan); return .{ .stmt = stmt }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
