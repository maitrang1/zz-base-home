// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the command line parser
// Flo: command word > flags > numbers at the edge > usage errors
// I/O: ct-ctrl-args.zig on argv slices
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "no words means help" { const args = try targ.parse(&.{}); try std.testing.expectEqualStrings("help", args.cmd); }
test "command and flags in any order" { const args = try targ.parse(&.{ "--json", "watch", "--max-checks", "3", "--conf", "x.json" }); try std.testing.expectEqualStrings("watch", args.cmd); try std.testing.expect(args.json); try std.testing.expectEqual(@as(u32, 3), args.maxc); try std.testing.expectEqualStrings("x.json", args.conf); }
test "setup keeps --yes, backfill keeps --force" { const one = try targ.parse(&.{ "setup", "--yes" }); try std.testing.expect(one.yes); const two = try targ.parse(&.{ "backfill", "--force" }); try std.testing.expect(two.force); }
test "days takes a number, 0 and big values pass, text fails" { try std.testing.expectEqual(@as(u32, 0), (try targ.parse(&.{ "backfill", "--days", "0" })).days); try std.testing.expectEqual(@as(u32, 4000000000), (try targ.parse(&.{ "backfill", "--days", "4000000000" })).days); try std.testing.expectError(error.BadUsage, targ.parse(&.{ "backfill", "--days", "ten" })); try std.testing.expectError(error.BadUsage, targ.parse(&.{ "backfill", "--days", "-1" })); }
test "a flag missing its value is a usage error" { try std.testing.expectError(error.BadUsage, targ.parse(&.{ "watch", "--max-checks" })); try std.testing.expectError(error.BadUsage, targ.parse(&.{ "watch", "--conf" })); }
test "unknown flag and a second word are usage errors" { try std.testing.expectError(error.BadUsage, targ.parse(&.{ "watch", "--nope" })); try std.testing.expectError(error.BadUsage, targ.parse(&.{ "watch", "now" })); }
test "help flag wins as the command" { try std.testing.expectEqualStrings("help", (try targ.parse(&.{"-h"})).cmd); try std.testing.expectEqualStrings("help", (try targ.parse(&.{ "--help", "watch" })).cmd); }
test "acct, from and live flags carry their values" { const args = try targ.parse(&.{ "migr", "--from", "D:\\old", "--acct", "a002", "--live" }); try std.testing.expectEqualStrings("migr", args.cmd); try std.testing.expectEqualStrings("D:\\old", args.from); try std.testing.expectEqualStrings("a002", args.acct); try std.testing.expect(args.live); const dflt = try targ.parse(&.{"migr"}); try std.testing.expect(!dflt.live); try std.testing.expectEqualStrings("", dflt.acct); }
test "acct and from need a value" { try std.testing.expectError(error.BadUsage, targ.parse(&.{ "watch", "--acct" })); try std.testing.expectError(error.BadUsage, targ.parse(&.{ "migr", "--from" })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
