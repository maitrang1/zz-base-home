// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for db-site-stor.zig
// Flo: alias every decl of the source > run its tests
// I/O: db-site-stor.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("db-site-stor.zig");
const sq = zsrc.sq;
const c = zsrc.c;
const DbErro = zsrc.DbErro;
const MIGR = zsrc.MIGR;
const SCHEMA_VERSION = zsrc.SCHEMA_VERSION;
const Stmt = zsrc.Stmt;
const Db = zsrc.Db;
const pathOf = zsrc.pathOf;
const openSite = zsrc.openSite;
const peekSite = zsrc.peekSite;
const tmpPath = zsrc.tmpPath;
test "open creates the schema; reopen keeps rows; UNIQUE clash is DbDup" {
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const p = try tmpPath(&tmp, std.testing.allocator, "t.db");
defer std.testing.allocator.free(p);
{
const db = try Db.open(p);
defer db.close();
try std.testing.expectEqual(SCHEMA_VERSION, try db.userVersion());
try db.exec("INSERT INTO deploy_log(idem,ts,run_id,target,branch,prod,state,url,note) VALUES('k',1,'r','pages','preview',0,'pending','','')");
}
const db2 = try Db.open(p);
defer db2.close();
try std.testing.expectEqual(@as(i64, 1), try db2.scalar("SELECT COUNT(*) FROM deploy_log"));
const dup = try db2.prep("INSERT INTO deploy_log(idem,ts,run_id,target,branch,prod,state,url,note) VALUES('k',2,'r','pages','preview',0,'pending','','')");
defer dup.done();
try std.testing.expectError(DbErro.DbDup, dup.step());
}
test "openRead never creates; a newer database is refused" {
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const p = try tmpPath(&tmp, std.testing.allocator, "r.db");
defer std.testing.allocator.free(p);
try std.testing.expectError(DbErro.DbOpen, Db.openRead(p));
{
const db = try Db.open(p);
defer db.close();
try db.exec("PRAGMA user_version=99");
}
try std.testing.expectError(DbErro.DbNewer, Db.open(p));
try std.testing.expectError(DbErro.DbNewer, Db.openRead(p));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
