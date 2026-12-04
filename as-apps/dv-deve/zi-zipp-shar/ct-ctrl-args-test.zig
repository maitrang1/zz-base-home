// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the argument reader
// Flo: good lines > flags > bad lines
// I/O: argv slices > Args or error.BadUsage
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig"); const eq = std.testing.expectEqual; const eqs = std.testing.expectEqualStrings;
test "command, one path, flags" { const aa = try targ.argsRead(&.{ "pack", "/x/app", "--live", "--out", "/y/a.zip", "--depth", "3", "--json" }); try eqs("pack", aa.cmdz); try eqs("/x/app", aa.pthz); try eq(true, aa.live); try eq(true, aa.json); try eqs("/y/a.zip", aa.outz); try eq(@as(u32, 3), aa.deep); }
test "bad lines are usage errors" { try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "pack", "a", "b" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{"--nope"})); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{"--out"})); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "z", "--depth", "0" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "z", "--depth", "x" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "pack", "--live", "--dry-run" })); }
test "help and empty" { const aa = try targ.argsRead(&.{"-h"}); try eq(true, aa.helz); const bb = try targ.argsRead(&.{}); try eqs("", bb.cmdz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
