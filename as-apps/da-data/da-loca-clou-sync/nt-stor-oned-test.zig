// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the OneDrive adapter against the mock
// Flo: has false > put > has true > a second put never overwrites > odd names encoded > errors typed
// I/O: nt-stor-oned.zig + te-rigz-main.zig
// ===================================================================
const std = @import("std"); const oned = @import("nt-stor-oned.zig"); const rig = @import("te-rigz-main.zig");
const NAME = "zalo/2026/12/t0123456789ab-000001-ab12cd34.seg";
test "put then has, bytes stored under the same path" { var rg: rig.Rig = undefined; try rg.up(); defer rg.down(); try std.testing.expect(!(try oned.has(&rg.ctx, NAME))); try oned.put(&rg.ctx, NAME, "\x00\xffdata"); try std.testing.expect(try oned.has(&rg.ctx, NAME)); try std.testing.expectEqualSlices(u8, "\x00\xffdata", rg.mk.fileOf(NAME).?); }
test "a second put on the same name is a quiet no-op: the first copy is kept" { var rg: rig.Rig = undefined; try rg.up(); defer rg.down(); try oned.put(&rg.ctx, NAME, "first"); try oned.put(&rg.ctx, NAME, "second"); try std.testing.expectEqualStrings("first", rg.mk.fileOf(NAME).?); try std.testing.expectEqual(@as(u32, 1), rg.mk.puts); }
test "spaces and non-ASCII in a path are encoded and decoded back" { var rg: rig.Rig = undefined; try rg.up(); defer rg.down(); try oned.put(&rg.ctx, "a b/é/x y.seg", "d"); try std.testing.expect(try oned.has(&rg.ctx, "a b/é/x y.seg")); try std.testing.expect(rg.mk.fileOf("a b/é/x y.seg") != null); }
test "quota reads used and total" { var rg: rig.Rig = undefined; try rg.up(); defer rg.down(); const quo = try oned.quota(&rg.ctx); try std.testing.expectEqual(@as(u64, 100), quo.used); try std.testing.expectEqual(@as(u64, 1000), quo.total); }
test "bad token is Unauth, 503 Server, 429 Throttle" { var rg: rig.Rig = undefined; try rg.up(); defer rg.down(); var bad = rg.fresh(); bad.acce = "WRONG"; try std.testing.expectError(error.Unauth, oned.has(&bad, NAME)); rg.mk.fail503 = 1; try std.testing.expectError(error.Server, oned.quota(&rg.ctx)); rg.mk.fail429 = 1; try std.testing.expectError(error.Throttle, oned.put(&rg.ctx, NAME, "x")); try std.testing.expectEqual(@as(u32, 0), rg.mk.puts); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
