// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-mast-seen: event ids once, file sizes remembered
// Flo: memory db > add and read > assert
// I/O: memory db only
// Run: zig build test -Dfile=st-mast-seen-test.zig
// ===================================================================
const std = @import("std"); const fixt = @import("te-mast-fixt.zig"); const ssto = @import("st-mast-seen.zig");
test "an id is remembered once; a file keeps its newest size" { var dbzz = try fixt.memo(std.testing.allocator); defer dbzz.close(); try std.testing.expect(!try ssto.have(&dbzz, "a:1")); try ssto.add(&dbzz, "a:1", "kocz.shor", 1); try ssto.add(&dbzz, "a:1", "kocz.shor", 2); try std.testing.expect(try ssto.have(&dbzz, "a:1")); try std.testing.expectEqual(@as(i64, 1), try ssto.countSeen(&dbzz)); try std.testing.expect((try ssto.fileSize(&dbzz, "f.ndj")) == null); try ssto.fileDone(&dbzz, "f.ndj", 10, 1); try ssto.fileDone(&dbzz, "f.ndj", 20, 2); try std.testing.expectEqual(@as(?i64, 20), try ssto.fileSize(&dbzz, "f.ndj")); try std.testing.expectEqual(@as(i64, 1), try ssto.countFile(&dbzz)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
