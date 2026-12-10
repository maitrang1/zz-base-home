// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for command-line parsing: flags, --rule name check, --max range, unknown and extra words, --dry-run with --live
// Flo: argv lists > argsRead > Args or BadUsage
// I/O: none (pure)
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig"); const tt = std.testing; const eq = tt.expectEqual; const es = tt.expectEqualStrings;
test "good argv" { const one = try targ.argsRead(&.{ "runz", "--rule", "old-jpgs", "--live", "--json", "--conf", "c.json" }); try es("runz", one.cmdz); try es("old-jpgs", one.rule); try tt.expect(one.live and one.json); try es("c.json", one.conf); const two = try targ.argsRead(&.{ "list", "--max", "1000" }); try eq(@as(?u32, 1000), two.maxz); try tt.expect((try targ.argsRead(&.{"-h"})).helz); }
test "bad argv = BadUsage" { for ([_][]const []const u8{ &.{ "runz", "--rule" }, &.{ "runz", "--rule", "Bad_Name" }, &.{ "list", "--max", "0" }, &.{ "list", "--max", "1001" }, &.{ "list", "--max", "x" }, &.{ "runz", "--zz" }, &.{ "stat", "more" }, &.{ "runz", "--dry-run", "--live" } }) |argv| try tt.expectError(error.BadUsage, targ.argsRead(argv)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
