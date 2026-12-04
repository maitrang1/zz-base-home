// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-grou-actl: counts by group, account, kind and window
// Flo: memory db > run rows (ok, failed, blocked) > assert counts
// I/O: memory db (tests) > pass or fail
// Run: zig build test -Dfile=st-grou-actl-test.zig
// ===================================================================
const std = @import("std"); const actl = @import("st-grou-actl.zig"); const fixt = @import("te-grou-fixt.zig"); const T = std.testing; const B = fixt.BASE;
test "post count and last time: ok post/rule runs in one group only" { var dbzz = try fixt.memo(T.allocator); defer dbzz.close(); try actl.insert(&dbzz, "post", "g1", "main", "p1", .okay, 0, B + 10, "r"); try actl.insert(&dbzz, "rule", "g1", "main", "v1", .okay, 0, B + 20, "r"); try actl.insert(&dbzz, "post", "g1", "main", "p2", .fail, 1, B + 30, "r"); try actl.insert(&dbzz, "post", "g1", "main", "p3", .bloc, 4, B + 40, "r"); try actl.insert(&dbzz, "pinm", "g1", "main", "v1", .okay, 0, B + 50, "r"); try actl.insert(&dbzz, "post", "g2", "main", "p4", .okay, 0, B + 60, "r");
try T.expectEqual(@as(i64, 2), try actl.postCount(&dbzz, "g1", B, B + 100)); try T.expectEqual(@as(i64, 1), try actl.postCount(&dbzz, "g1", B + 15, B + 100)); try T.expectEqual(@as(i64, B + 20), try actl.postLast(&dbzz, "g1")); try T.expectEqual(@as(i64, 0), try actl.postLast(&dbzz, "g9")); try T.expectEqual(@as(i64, 1), try actl.failCount(&dbzz, "g1", "post", B, B + 100)); try T.expectEqual(@as(i64, 6), try actl.countFrom(&dbzz, B, B + 100)); }
test "member count per account: ran (ok or failed), not blocked, not other accounts or kinds" { var dbzz = try fixt.memo(T.allocator); defer dbzz.close(); try actl.insert(&dbzz, "addm", "g1", "main", "Lan", .okay, 0, B, "r"); try actl.insert(&dbzz, "delm", "g2", "main", "Mai", .fail, 1, B, "r"); try actl.insert(&dbzz, "depu", "g1", "main", "Bao", .bloc, 4, B, "r"); try actl.insert(&dbzz, "addm", "g3", "shop2", "Ha", .okay, 0, B, "r"); try actl.insert(&dbzz, "post", "g1", "main", "p1", .okay, 0, B, "r"); try T.expectEqual(@as(i64, 2), try actl.membCount(&dbzz, "main", B, B + 1)); try T.expectEqual(@as(i64, 0), try actl.membCount(&dbzz, "main", B + 1, B + 2)); try T.expectEqual(@as(i64, 1), try actl.membCount(&dbzz, "shop2", B, B + 1)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
