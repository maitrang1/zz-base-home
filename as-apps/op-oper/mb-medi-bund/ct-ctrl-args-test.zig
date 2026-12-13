// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for command line parsing: flags in any order, values, --max range, show id, refusals
// Flo: argv slice > argsRead > Args or BadUsage
// I/O: pure
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
const tt = std.testing;
test "copy with every flag in any order" { const args = try targ.argsRead(&.{ "--live", "copy", "--max", "5", "--nich", "cars", "--gone", "--json", "--conf", "c.json" }); try tt.expectEqualStrings("copy", args.cmdz); try tt.expect(args.live and args.gone and args.json); try tt.expectEqual(@as(?u32, 5), args.maxz); try tt.expectEqualStrings("cars", args.nich); try tt.expectEqualStrings("c.json", args.conf); }
test "dele with --live; copy with --moved" { const one = try targ.argsRead(&.{ "dele", "--nich", "cars", "--live" }); try tt.expectEqualStrings("dele", one.cmdz); try tt.expect(one.live and !one.movd); const two = try targ.argsRead(&.{ "copy", "--moved", "--nich", "cars" }); try tt.expect(two.movd and !two.live); }
test "show takes one 16-hex bundle id" { const args = try targ.argsRead(&.{ "show", "0123456789abcdef", "--nich", "cars" }); try tt.expectEqualStrings("0123456789abcdef", args.iden); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "show", "XYZ" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "show", "0123456789abcdef", "0123456789abcdef" })); }
test "down takes --bund, a 16-hex bundle id" { const args = try targ.argsRead(&.{ "down", "--bund", "0123456789abcdef", "--nich", "cars", "--live" }); try tt.expectEqualStrings("down", args.cmdz); try tt.expectEqualStrings("0123456789abcdef", args.bund); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "down", "--bund", "XYZ" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "down", "--bund" })); }
test "refusals: unknown flag, missing value, bad niche, --max out of range, dry-run with live, extra word" { try tt.expectError(error.BadUsage, targ.argsRead(&.{ "link", "--fast" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "link", "--nich" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "link", "--nich", "Cars" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "copy", "--max", "0" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "copy", "--max", "1001" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "copy", "--max", "x" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "link", "--dry-run", "--live" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "link", "more" })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
