// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for inbox memory: seen ids and read files
// ===================================================================
const std = @import("std"); const sche = @import("st-trac-sche.zig"); const ssto = @import("st-trac-seen.zig");
test "have and add, repeat add is ignored" { var dbzz = try sche.memoOpen(std.testing.allocator, .{}); defer dbzz.close(); try std.testing.expect(!try ssto.have(&dbzz, "x")); try ssto.add(&dbzz, "x", "kind", 1); try std.testing.expect(try ssto.have(&dbzz, "x")); try ssto.add(&dbzz, "x", "kind", 2); try std.testing.expectEqual(@as(i64, 1), try ssto.countSeen(&dbzz)); }
test "fileSize missing is null, fileDone upserts size" { var dbzz = try sche.memoOpen(std.testing.allocator, .{}); defer dbzz.close(); try std.testing.expect((try ssto.fileSize(&dbzz, "p1")) == null); try ssto.fileDone(&dbzz, "p1", 100, 1); try std.testing.expectEqual(@as(i64, 100), (try ssto.fileSize(&dbzz, "p1")).?); try ssto.fileDone(&dbzz, "p1", 200, 2); try std.testing.expectEqual(@as(i64, 200), (try ssto.fileSize(&dbzz, "p1")).?); try std.testing.expectEqual(@as(i64, 1), try ssto.countFile(&dbzz)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
