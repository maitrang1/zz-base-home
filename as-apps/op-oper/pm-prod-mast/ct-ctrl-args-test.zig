// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the command line reader: flags in any order, show code, mark code + status, list filters, refusals
// Flo: argv > argsRead > Args or BadUsage
// I/O: none (pure)
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig"); const tt = std.testing;
test "flags in any order; impo live; list filters" { const one = try targ.argsRead(&.{ "--live", "impo", "--nich", "cars", "--json" }); try tt.expectEqualStrings("impo", one.cmdz); try tt.expect(one.live and one.json); try tt.expectEqualStrings("cars", one.nich); const two = try targ.argsRead(&.{ "list", "--stat", "sold", "--max", "7", "--nich", "cars", "--conf", "c.json" }); try tt.expectEqualStrings("sold", two.stat); try tt.expectEqual(@as(?u32, 7), two.maxz); try tt.expectEqualStrings("c.json", two.conf); }
test "show takes one code; mark takes a code and a status" { const shw = try targ.argsRead(&.{ "show", "cars_K3M9_QXH7", "--nich", "cars" }); try tt.expectEqualStrings("cars_K3M9_QXH7", shw.code); const mrk = try targ.argsRead(&.{ "mark", "cars k3m9 qxh7", "sold", "--nich", "cars", "--live" }); try tt.expectEqualStrings("cars k3m9 qxh7", mrk.code); try tt.expectEqualStrings("sold", mrk.toto); }
test "refused: unknown flag, missing value, bad niche, bad --max, extra words, dry-run with live, long code" { for ([_][]const []const u8{ &.{ "impo", "--fast" }, &.{ "impo", "--nich" }, &.{ "impo", "--nich", "CARS" }, &.{ "list", "--max", "0" }, &.{ "list", "--max", "1001" }, &.{ "list", "--max", "x" }, &.{ "impo", "extra" }, &.{ "show", "a", "b" }, &.{ "mark", "a", "sold", "x" }, &.{ "impo", "--live", "--dry-run" } }) |argv| try tt.expectError(error.BadUsage, targ.argsRead(argv)); const long: [65]u8 = @splat('a'); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "show", &long })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
