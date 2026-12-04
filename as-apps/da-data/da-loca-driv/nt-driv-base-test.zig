// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the shared Drive call helpers
// Flo: query escape > number parse > JSON string > pace gap
// I/O: nt-driv-base.zig (pure + clock)
// ===================================================================
const std = @import("std"); const base = @import("nt-driv-base.zig");
test "query escape: quote and backslash get a backslash, rest stays" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const a = ar.allocator(); try std.testing.expectEqualStrings("it\\'s a\\\\b", try base.qEsc(a, "it's a\\b")); try std.testing.expectEqualStrings("Xe ô tô", try base.qEsc(a, "Xe ô tô")); try std.testing.expectEqualStrings("", try base.qEsc(a, "")); }
test "number parse: bad text is 0; JSON string escapes" { try std.testing.expectEqual(@as(u64, 15000000000), base.numOf("15000000000")); try std.testing.expectEqual(@as(u64, 0), base.numOf("x1")); try std.testing.expectEqual(@as(u64, 0), base.numOf("")); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); try std.testing.expectEqualStrings("\"a\\\"b\\nc\"", try base.jsonStr(ar.allocator(), "a\"b\nc")); }
test "pace waits the gap between two calls, not before the first" { var ctx: base.Ctx = .{ .aren = std.testing.allocator, .iozz = std.testing.io, .cfg = .{ .shee_gapp_msec = 60 }, .acce = "", .mill = 1000 }; const t0 = base.nowMs(std.testing.io); base.pace(&ctx); const t1 = base.nowMs(std.testing.io); try std.testing.expect(t1 - t0 < 50); base.pace(&ctx); const t2 = base.nowMs(std.testing.io); try std.testing.expect(t2 - t1 >= 55); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
