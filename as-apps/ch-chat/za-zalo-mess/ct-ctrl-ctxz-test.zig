// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the account pick
// Flo: one account default > named account > unknown name > several without a name
// I/O: ct-ctrl-ctxz.zig acctOf on alias lists
// ===================================================================
const std = @import("std"); const cx = @import("ct-ctrl-ctxz.zig");
test "one account is the default, a name picks the same one" { const one = [_][]const u8{"a001"}; try std.testing.expectEqualStrings("a001", try cx.acctOf(&one, "")); try std.testing.expectEqualStrings("a001", try cx.acctOf(&one, "a001")); }
test "a name picks that account out of several" { const two = [_][]const u8{ "a001", "b002" }; try std.testing.expectEqualStrings("b002", try cx.acctOf(&two, "b002")); }
test "several accounts without a name need one" { const two = [_][]const u8{ "a001", "b002" }; try std.testing.expectError(error.BadUsage, cx.acctOf(&two, "")); }
test "an unknown or odd name is refused, never used as a path" { const two = [_][]const u8{ "a001", "b002" }; try std.testing.expectError(error.BadUsage, cx.acctOf(&two, "c003")); try std.testing.expectError(error.BadUsage, cx.acctOf(&two, "..")); try std.testing.expectError(error.BadUsage, cx.acctOf(&two, "A001")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
