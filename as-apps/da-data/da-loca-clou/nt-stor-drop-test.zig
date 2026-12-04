// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the Dropbox adapter against the mock
// Flo: has false > put > has true > a second put never overwrites > quota > errors typed
// I/O: nt-stor-drop.zig + te-rigz-main.zig
// ===================================================================
const std = @import("std"); const drop = @import("nt-stor-drop.zig"); const rig = @import("te-rigz-main.zig");
const NAME = "zalo/2026/12/t0123456789ab-000001-ab12cd34.seg";
test "put then has, stored under /<path> with the bytes intact" { var rg: rig.Rig = undefined; try rg.up(); defer rg.down(); try std.testing.expect(!(try drop.has(&rg.ctx, NAME))); try drop.put(&rg.ctx, NAME, "\x00\xffdata"); try std.testing.expect(try drop.has(&rg.ctx, NAME)); try std.testing.expectEqualSlices(u8, "\x00\xffdata", rg.mk.fileOf("/zalo/2026/12/t0123456789ab-000001-ab12cd34.seg").?); }
test "a second put on the same name is a quiet no-op" { var rg: rig.Rig = undefined; try rg.up(); defer rg.down(); try drop.put(&rg.ctx, NAME, "first"); try drop.put(&rg.ctx, NAME, "second"); try std.testing.expectEqualStrings("first", rg.mk.fileOf("/zalo/2026/12/t0123456789ab-000001-ab12cd34.seg").?); try std.testing.expectEqual(@as(u32, 1), rg.mk.puts); }
test "quota reads used and allocated" { var rg: rig.Rig = undefined; try rg.up(); defer rg.down(); const quo = try drop.quota(&rg.ctx); try std.testing.expectEqual(@as(u64, 100), quo.used); try std.testing.expectEqual(@as(u64, 1000), quo.total); }
test "bad token is Unauth, 503 Server, 429 Throttle" { var rg: rig.Rig = undefined; try rg.up(); defer rg.down(); var bad = rg.fresh(); bad.acce = "WRONG"; try std.testing.expectError(error.Unauth, drop.has(&bad, NAME)); rg.mk.fail503 = 1; try std.testing.expectError(error.Server, drop.quota(&rg.ctx)); rg.mk.fail429 = 1; try std.testing.expectError(error.Throttle, drop.put(&rg.ctx, NAME, "x")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
