// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the command line parser
// Flo: defaults > flags anywhere > values > usage errors (unknown flag, missing value, extra word, live with dry-run) > help wins
// I/O: ct-ctrl-args.zig (pure)
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "no words is help; command, argument and flags in any order" { try std.testing.expectEqualStrings("help", (try targ.parse(&.{})).cmd); const got = try targ.parse(&.{ "--live", "link", "--json", "cars/a.csv", "--yes", "--conf", "c.json" }); try std.testing.expectEqualStrings("link", got.cmd); try std.testing.expectEqualStrings("cars/a.csv", got.argz); try std.testing.expect(got.live and got.json and got.yes and !got.dryz); try std.testing.expectEqualStrings("c.json", got.conf); try std.testing.expect((try targ.parse(&.{ "sync", "--dry-run" })).dryz); }
test "usage errors" { try std.testing.expectError(error.BadUsage, targ.parse(&.{ "sync", "--force" })); try std.testing.expectError(error.BadUsage, targ.parse(&.{ "sync", "--conf" })); try std.testing.expectError(error.BadUsage, targ.parse(&.{ "link", "a", "b" })); try std.testing.expectError(error.BadUsage, targ.parse(&.{ "sync", "--live", "--dry-run" })); }
test "help flag wins over the command" { try std.testing.expectEqualStrings("help", (try targ.parse(&.{ "sync", "--help" })).cmd); try std.testing.expectEqualStrings("help", (try targ.parse(&.{ "-h", "status" })).cmd); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
