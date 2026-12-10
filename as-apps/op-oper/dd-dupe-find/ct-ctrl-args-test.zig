// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for command line words: flags in any order, one listing id for show, refusals
// Flo: argv slices > argsRead > Args or BadUsage
// I/O: in-memory only
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
const tt = std.testing;
test "hash with every flag in any order; find with --live" { const args = try targ.argsRead(&.{ "--live", "hash", "--max", "5", "--nich", "cars", "--json", "--conf", "c.json" }); try tt.expectEqualStrings("hash", args.cmdz); try tt.expect(args.live and args.json); try tt.expectEqual(@as(?u32, 5), args.maxz); try tt.expectEqualStrings("cars", args.nich); try tt.expectEqualStrings("c.json", args.conf); const two = try targ.argsRead(&.{ "find", "--nich", "cars", "--live" }); try tt.expect(two.live and two.maxz == null); }
test "show takes one 16-hex listing id" { const args = try targ.argsRead(&.{ "show", "0123456789abcdef", "--nich", "cars" }); try tt.expectEqualStrings("0123456789abcdef", args.iden); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "show", "XYZ" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "show", "0123456789abcdef", "0123456789abcdef" })); }
test "refusals: unknown flag, missing value, bad niche, --max out of range, dry-run with live, extra word" { try tt.expectError(error.BadUsage, targ.argsRead(&.{ "find", "--fast" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "find", "--nich" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "find", "--nich", "Cars" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "hash", "--max", "0" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "hash", "--max", "1001" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "hash", "--max", "x" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "find", "--dry-run", "--live" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "find", "more" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "hash", "--gone" })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
