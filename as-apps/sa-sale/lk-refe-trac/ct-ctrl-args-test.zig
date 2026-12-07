// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for argv parsing
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "cmdz and sele positional words" { const args = try targ.argsRead(&.{ "list", "x" }); try std.testing.expectEqualStrings("list", args.cmdz); try std.testing.expectEqualStrings("x", args.sele); }
test "flags with values parse" { const args = try targ.argsRead(&.{ "list", "--matc", "conf", "--limit", "5", "--skip", "2" }); try std.testing.expectEqualStrings("conf", args.matc); try std.testing.expectEqual(@as(u32, 5), args.limz.?); try std.testing.expectEqual(@as(u32, 2), args.skip); }
test "switches toggle" { const args = try targ.argsRead(&.{ "stat", "--json", "--live" }); try std.testing.expect(args.json); try std.testing.expect(args.live); }
test "dry-run and live together errors" { try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "trak", "f", "--dry-run", "--live" })); }
test "unknown flag errors" { try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "stat", "--bogus" })); }
test "missing value after flag errors" { try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "--limit" })); }
test "too many positional words errors" { try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "view", "a", "b" })); }
test "not-a-number for an int flag errors" { try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "--limit", "x" })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
