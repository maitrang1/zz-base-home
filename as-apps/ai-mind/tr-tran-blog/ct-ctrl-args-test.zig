// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the argument reader
// Flo: good lines > flags > bad lines
// I/O: argv slices > Args or error.BadUsage
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig"); const eq = std.testing.expectEqual; const eqs = std.testing.expectEqualStrings;
test "command and flags" { const aa = try targ.argsRead(&.{ "tran", "--slug", "my-post", "--lang", "vi", "--limit", "3", "--skip-have", "--live", "--site", "/x" }); try eqs("tran", aa.cmdz); try eqs("my-post", aa.slug); try eqs("vi", aa.lang); try eq(@as(u32, 3), aa.limt); try eq(true, aa.skip); try eq(true, aa.live); try eqs("/x", aa.site); }
test "bad lines are usage errors" { try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "tran", "extra" , "x" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{"--nope"})); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{"--slug"})); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "tran", "--limit", "0" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "tran", "--limit", "x" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "tran", "--live", "--dry-run" })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
