// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ~ path expansion
// ===================================================================
const std = @import("std"); const pexp = @import("ut-path-expa.zig");
test "no tilde copies as is" { const out = try pexp.pathExpa(std.testing.allocator, "/home/x", "/abs/path"); defer std.testing.allocator.free(out); try std.testing.expectEqualStrings("/abs/path", out); }
test "tilde joins with home" { const out = try pexp.pathExpa(std.testing.allocator, "/home/x", "~/data"); defer std.testing.allocator.free(out); try std.testing.expectEqualStrings("/home/x/data", out); }
test "lone tilde joins with home" { const out = try pexp.pathExpa(std.testing.allocator, "/home/x", "~"); defer std.testing.allocator.free(out); try std.testing.expectEqualStrings("/home/x", out); }
test "empty path errors" { try std.testing.expectError(error.BadPath, pexp.pathExpa(std.testing.allocator, "/home/x", "")); }
test "no home errors on tilde" { try std.testing.expectError(error.NoHome, pexp.pathExpa(std.testing.allocator, "", "~/data")); }
test "tilde mid word errors" { try std.testing.expectError(error.BadPath, pexp.pathExpa(std.testing.allocator, "/home/x", "~abc")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
