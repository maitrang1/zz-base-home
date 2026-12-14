// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The sent log of one partner: what reached which group, when
// Flo: open (create table) > add a row per delivered item > answer done, last send, day counts
// I/O: SQLite file in the partner folder <> rows; no post text stored
// ===================================================================
const std = @import("std"); const sqli = @import("st-post-sqli.zig");
const SCHE = [_][:0]const u8{"CREATE TABLE sent(seqz INTEGER PRIMARY KEY, post TEXT NOT NULL, grou TEXT NOT NULL, item TEXT NOT NULL, okay TEXT NOT NULL CHECK(okay IN ('sent','skip','pend')), timz INTEGER NOT NULL);CREATE INDEX sent_grou ON sent(grou, timz);"};
const CF = .{ .sync = "FULL" };
pub const Sent = struct { dbzz: sqli.Dbzz,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8, busy: u32) !Sent { var dbzz = try sqli.Dbzz.open(path, false, busy, CF.sync); errdefer dbzz.close(); try dbzz.migr(allo, &SCHE); return .{ .dbzz = dbzz }; }
pub fn read(path: [:0]const u8, busy: u32) !Sent { return .{ .dbzz = try sqli.Dbzz.open(path, true, busy, CF.sync) }; }
pub fn close(self: *Sent) void { self.dbzz.close(); }
pub fn add(self: *Sent, post: []const u8, grou: []const u8, item: []const u8, okay: []const u8, timz: i64) !void { var stm = try self.dbzz.prep("INSERT INTO sent(post,grou,item,okay,timz) VALUES(?,?,?,?,?);"); defer stm.fini(); try stm.bindText(1, post); try stm.bindText(2, grou); try stm.bindText(3, item); try stm.bindText(4, okay); try stm.bindIntz(5, timz); _ = try stm.step(); }
pub fn done(self: *Sent, post: []const u8, grou: []const u8, item: []const u8, floor: i64) !bool { var stm = try self.dbzz.prep("SELECT 1 FROM sent WHERE post=? AND grou=? AND item=? AND timz>? LIMIT 1;"); defer stm.fini(); try stm.bindText(1, post); try stm.bindText(2, grou); try stm.bindText(3, item); try stm.bindIntz(4, floor); return stm.step(); }
// pend = a call went out and its end is not known
pub fn pending(self: *Sent, post: []const u8) !bool { var stm = try self.dbzz.prep("SELECT 1 FROM sent WHERE post=? AND okay='pend' LIMIT 1;"); defer stm.fini(); try stm.bindText(1, post); return stm.step(); }
pub fn unpend(self: *Sent, post: []const u8) !void { var stm = try self.dbzz.prep("DELETE FROM sent WHERE post=? AND okay='pend';"); defer stm.fini(); try stm.bindText(1, post); _ = try stm.step(); }
pub fn last(self: *Sent, grou: []const u8) !i64 { var stm = try self.dbzz.prep("SELECT COALESCE(MAX(timz),0) FROM sent WHERE grou=? AND okay='sent';"); defer stm.fini(); try stm.bindText(1, grou); return if (try stm.step()) stm.colzIntz(0) else 0; }
pub fn grouDay(self: *Sent, grou: []const u8, since: i64) !u32 { var stm = try self.dbzz.prep("SELECT COUNT(DISTINCT post) FROM sent WHERE grou=? AND okay='sent' AND timz>=?;"); defer stm.fini(); try stm.bindText(1, grou); try stm.bindIntz(2, since); return if (try stm.step()) @intCast(stm.colzIntz(0)) else 0; }
pub fn partDay(self: *Sent, since: i64) !u32 { var stm = try self.dbzz.prep("SELECT COUNT(*) FROM (SELECT DISTINCT post, grou FROM sent WHERE okay='sent' AND timz>=?);"); defer stm.fini(); try stm.bindIntz(1, since); return if (try stm.step()) @intCast(stm.colzIntz(0)) else 0; } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
