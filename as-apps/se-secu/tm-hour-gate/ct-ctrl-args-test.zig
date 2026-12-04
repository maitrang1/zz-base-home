// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: every flag, numbers, repeats, usage errors
// Flo: feed argv slices > assert Args fields or BadUsage
// I/O: none
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command and every flag" { const argz = [_][]const u8{ "chek", "--cont", "u1", "--chan", "zalo_oa", "--now", "12345", "--after", "7", "--limit", "5", "--live", "--json", "--conf", "c.json" }; const args = try targ.argsRead(&argz); try std.testing.expectEqualStrings("chek", args.cmdz); try std.testing.expectEqualStrings("u1", args.cont.?); try std.testing.expectEqualStrings("zalo_oa", args.chan.?); try std.testing.expectEqual(@as(i64, 12345), args.now.?); try std.testing.expectEqual(@as(u64, 7), args.after); try std.testing.expectEqual(@as(u32, 5), args.limz); try std.testing.expect(args.live and args.json); try std.testing.expectEqualStrings("c.json", args.conf); }
test "defaults: limit 100, after 0, nothing set, dry-run by default" { const args = try targ.argsRead(&.{"stat"}); try std.testing.expectEqual(@as(u32, 100), args.limz); try std.testing.expectEqual(@as(u64, 0), args.after); try std.testing.expect(!args.live and !args.json and args.cont == null and args.now == null); }
test "a value flag given twice is refused (no silent last-wins on --cont or --now)" { try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "chek", "--cont", "u1", "--cont", "u2" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "chek", "--now", "1", "--now", "2" })); }
test "usage errors: unknown flag, missing value, bad number, two commands, --live with --dry-run" { try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "stat", "--bogus" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "chek", "--cont" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "outb", "--after", "x" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "outb", "--limit", "-1" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "stat", "list" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "mark", "--live", "--dry-run" })); }
test "-h and --help set help" { try std.testing.expect((try targ.argsRead(&.{"-h"})).helz); try std.testing.expect((try targ.argsRead(&.{ "chek", "--help" })).helz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
