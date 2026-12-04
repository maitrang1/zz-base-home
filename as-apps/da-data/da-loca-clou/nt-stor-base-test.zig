// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the shared adapter helpers
// Flo: path encoding per segment > number parsing > bearer call with a classified error
// I/O: nt-stor-base.zig + te-rigz-main.zig
// ===================================================================
const std = @import("std"); const base = @import("nt-stor-base.zig"); const rig = @import("te-rigz-main.zig");
test "path encoding keeps slashes, encodes each segment" { var arn = std.heap.ArenaAllocator.init(std.testing.allocator); defer arn.deinit(); try std.testing.expectEqualStrings("a%20b/c%27d/e.seg", try base.pathEnc(arn.allocator(), "a b/c'd/e.seg")); try std.testing.expectEqualStrings("", try base.pathEnc(arn.allocator(), "")); try std.testing.expectEqualStrings("a//b", try base.pathEnc(arn.allocator(), "a//b")); }
test "number parsing: digits, huge, junk, empty, negative" { try std.testing.expectEqual(@as(u64, 15), base.numOf("15")); try std.testing.expectEqual(@as(u64, 0), base.numOf("")); try std.testing.expectEqual(@as(u64, 0), base.numOf("x1")); try std.testing.expectEqual(@as(u64, 0), base.numOf("-5")); try std.testing.expectEqual(@as(u64, 0), base.numOf("99999999999999999999999")); try std.testing.expectEqual(std.math.maxInt(u64), base.numOf("18446744073709551615")); }
test "call returns the body on 2xx and a typed error otherwise" { var rg: rig.Rig = undefined; try rg.up(); defer rg.down(); const url = try std.fmt.allocPrint(rg.arn.allocator(), "{s}/me/drive", .{rg.urlz}); const body = try base.call(&rg.ctx, .GET, url, &.{}, "", ""); try std.testing.expect(std.mem.indexOf(u8, body, "quota") != null); const none = try std.fmt.allocPrint(rg.arn.allocator(), "{s}/nope", .{rg.urlz}); try std.testing.expectError(error.NotFound, base.call(&rg.ctx, .GET, none, &.{}, "", "")); var bad = rg.fresh(); bad.acce = "x"; try std.testing.expectError(error.Unauth, base.call(&bad, .GET, url, &.{}, "", "")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
