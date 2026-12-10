// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test for schema step 2: channel ids shor > long and fbmp > shor in copy, hist and evnt, versions and rows kept, nothing clashes
// Flo: scratch DB at step 1 + rows with the old ids > migrate to the last step > new ids, same counts
// I/O: scratch folder only
// Run: zig build test -Dfile=st-copy-schm-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-copy-schm.zig"); const tt = std.testing;
fn cntz(db: *sq.Db, sqlz: [:0]const u8) !i64 { var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
test "step 2 renames the channels in copy, hist and evnt; every row and version kept" { var tmpz = tt.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const path = try std.fmt.allocPrintSentinel(aa, ".zig-cache/tmp/{s}/m.db", .{tmpz.sub_path}, 0); var db = try sq.Db.open(path); defer db.close(); try db.migr(aa, schm.STEP[0..1]);
try db.exec("INSERT INTO copy VALUES('p1','fbmp','c1','curr',2,'h','rule','',0,'','t','c','',1,1); INSERT INTO copy VALUES('p1','shor','c1','curr',3,'h','rule','',0,'','t','c','s',1,1); INSERT INTO hist(prod_priv, chan, vers, sorc, titl, capt, scri, time_made) VALUES('p1','fbmp',1,'rule','t','c','',1),('p1','shor',1,'rule','t','c','s',1),('p1','shor',2,'rule','t','c','s',1); INSERT INTO evnt(kind, prod_priv, prod_publ, chan, vers, time_made) VALUES('copy_new','p1','c1','fbmp',1,1),('copy_new','p1','c1','shor',1,1);");
try db.migr(aa, &schm.STEP); try tt.expectEqual(@as(i64, 2), try db.verGet()); try tt.expectEqual(@as(i64, 2), try cntz(&db, "SELECT count(*) FROM copy;")); try tt.expectEqual(@as(i64, 1), try cntz(&db, "SELECT count(*) FROM copy WHERE chan='shor' AND vers=2;")); try tt.expectEqual(@as(i64, 1), try cntz(&db, "SELECT count(*) FROM copy WHERE chan='long' AND vers=3 AND scri='s';")); try tt.expectEqual(@as(i64, 0), try cntz(&db, "SELECT count(*) FROM copy WHERE chan IN ('fbmp','zzzz');"));
try tt.expectEqual(@as(i64, 1), try cntz(&db, "SELECT count(*) FROM hist WHERE chan='shor';")); try tt.expectEqual(@as(i64, 2), try cntz(&db, "SELECT count(*) FROM hist WHERE chan='long';")); try tt.expectEqual(@as(i64, 1), try cntz(&db, "SELECT count(*) FROM evnt WHERE chan='shor';")); try tt.expectEqual(@as(i64, 1), try cntz(&db, "SELECT count(*) FROM evnt WHERE chan='long';")); try tt.expectEqual(@as(i64, 0), try cntz(&db, "SELECT count(*) FROM evnt WHERE chan IN ('fbmp','zzzz');")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
