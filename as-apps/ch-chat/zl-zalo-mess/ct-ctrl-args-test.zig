// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the command line parser
// Flo: command word > flags > numbers at the edge > usage errors
// I/O: ct-ctrl-args.zig on argv slices
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "no words means help" { const args = try targ.parse(&.{}); try std.testing.expectEqualStrings("help", args.cmd); }
test "command and flags in any order" { const args = try targ.parse(&.{ "--json", "watch", "--max-checks", "3", "--conf", "x.json" }); try std.testing.expectEqualStrings("watch", args.cmd); try std.testing.expect(args.json); try std.testing.expectEqual(@as(u32, 3), args.maxc); try std.testing.expectEqualStrings("x.json", args.conf); }
test "setup keeps --yes, seal keeps --force" { const one = try targ.parse(&.{ "setup", "--yes" }); try std.testing.expect(one.yes); const two = try targ.parse(&.{ "seal", "--force" }); try std.testing.expect(two.force); }
test "days takes a number, 0 and big values pass, text fails" { try std.testing.expectEqual(@as(u32, 0), (try targ.parse(&.{ "backfill", "--days", "0" })).days); try std.testing.expectEqual(@as(u32, 4000000000), (try targ.parse(&.{ "backfill", "--days", "4000000000" })).days); try std.testing.expectError(error.BadUsage, targ.parse(&.{ "backfill", "--days", "ten" })); try std.testing.expectError(error.BadUsage, targ.parse(&.{ "backfill", "--days", "-1" })); }
test "a flag missing its value is a usage error" { try std.testing.expectError(error.BadUsage, targ.parse(&.{ "watch", "--max-checks" })); try std.testing.expectError(error.BadUsage, targ.parse(&.{ "watch", "--conf" })); }
test "unknown flag and a second word are usage errors" { try std.testing.expectError(error.BadUsage, targ.parse(&.{ "watch", "--live" })); try std.testing.expectError(error.BadUsage, targ.parse(&.{ "watch", "now" })); }
test "help flag wins as the command" { try std.testing.expectEqualStrings("help", (try targ.parse(&.{"-h"})).cmd); try std.testing.expectEqualStrings("help", (try targ.parse(&.{ "--help", "watch" })).cmd); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
