// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for command-line parsing: flags, --day and show <day> checked, --max range, unknown and extra words, --dry-run with --live
// Flo: argv lists > argsRead > Args or BadUsage
// I/O: none (pure)
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig"); const tt = std.testing; const eq = tt.expectEqual; const es = tt.expectEqualStrings;
test "good argv" { const one = try targ.argsRead(&.{ "dige", "--day", "2026-12-08", "--live", "--json", "--conf", "c.json" }); try es("dige", one.cmdz); try es("2026-12-08", one.day); try tt.expect(one.live and one.json); try es("c.json", one.conf); const two = try targ.argsRead(&.{ "show", "2024-02-29" }); try es("2024-02-29", two.day); const thr = try targ.argsRead(&.{ "list", "--max", "1000" }); try eq(@as(?u32, 1000), thr.maxz); try tt.expect((try targ.argsRead(&.{"-h"})).helz); }
test "bad argv = BadUsage" { for ([_][]const []const u8{ &.{ "dige", "--day" }, &.{ "dige", "--day", "2026-02-30" }, &.{ "dige", "--day", "2026-12-08", "--day", "2026-12-07" }, &.{ "show", "08-12-2026" }, &.{ "show", "2026-12-08", "x" }, &.{ "list", "--max", "0" }, &.{ "list", "--max", "1001" }, &.{ "list", "--max", "x" }, &.{ "dige", "--zz" }, &.{ "stat", "more" }, &.{ "dige", "--dry-run", "--live" } }) |argv| try tt.expectError(error.BadUsage, targ.argsRead(argv)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
