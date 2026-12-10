// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the command line reader: flags in any order, values, show's bundle id, usage errors
// Flo: argv lists > argsRead > fields or BadUsage
// I/O: none > pass or fail
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command and every flag, any order" { const args = try targ.argsRead(&.{ "--nich", "cars", "bund", "--live", "--json", "--conf", "c.json" }); try std.testing.expectEqualStrings("bund", args.cmdz); try std.testing.expectEqualStrings("cars", args.nich); try std.testing.expectEqualStrings("c.json", args.conf); try std.testing.expect(args.live and args.json and !args.dryz and !args.helz); }
test "defaults: nothing on, no niche (there is no default niche), empty argv" { const args = try targ.argsRead(&.{"stat"}); try std.testing.expect(!args.live and !args.json and args.nich.len == 0 and args.iden.len == 0); try std.testing.expectEqualStrings("", (try targ.argsRead(&.{})).cmdz); try std.testing.expect((try targ.argsRead(&.{"-h"})).helz); try std.testing.expect((try targ.argsRead(&.{"--help"})).helz); }
test "show takes one bundle id of 16 hex letters" { const args = try targ.argsRead(&.{ "show", "0123456789abcdef", "--nich", "cars" }); try std.testing.expectEqualStrings("0123456789abcdef", args.iden); for ([_][]const u8{ "0123456789ABCDEF", "0123456789abcde", "0123456789abcdeg", "../../x" }) |bad| try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "show", bad })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "show", "0123456789abcdef", "0123456789abcdef" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "chek", "0123456789abcdef" })); }
test "usage errors: unknown flag, missing value, bad niche id, extra word, dry-run with live" { try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "stat", "--bogus" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "bund", "--nich" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "bund", "--conf" })); for ([_][]const u8{ "Cars", "car", "carss", "c4rs", "" }) |bad| try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "bund", "--nich", bad })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "stat", "extra" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "bund", "--dry-run", "--live" })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
