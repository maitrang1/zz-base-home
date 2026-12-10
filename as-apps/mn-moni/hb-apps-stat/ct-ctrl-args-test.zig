// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for argument parsing: commands, flags, the show name, bad input
// Flo: argsRead cases > Args or BadUsage
// I/O: none
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig"); const tt = std.testing;
test "good args" { const runz = try targ.argsRead(&.{ "runz", "--live", "--json" }); try tt.expect(runz.live and runz.json); try tt.expectEqualStrings("runz", runz.cmdz); const list = try targ.argsRead(&.{ "list", "--stat", "redz", "--max", "5", "--conf", "c.json" }); try tt.expectEqualStrings("redz", list.stat); try tt.expectEqual(@as(?u32, 5), list.maxz); try tt.expectEqualStrings("c.json", list.conf); const show = try targ.argsRead(&.{ "show", "puls-04mi" }); try tt.expectEqualStrings("puls-04mi", show.name); try tt.expect((try targ.argsRead(&.{"-h"})).helz); }
test "bad args" { for ([_][]const []const u8{ &.{ "list", "--stat", "red" }, &.{ "list", "--max", "0" }, &.{ "list", "--max", "1001" }, &.{ "list", "--max" }, &.{ "show", "Bad Name" }, &.{ "show", "a", "b" }, &.{ "runz", "--zzzz" }, &.{ "runz", "--live", "--dry-run" }, &.{ "stat", "extra" } }) |argv| try tt.expectError(error.BadUsage, targ.argsRead(argv)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
