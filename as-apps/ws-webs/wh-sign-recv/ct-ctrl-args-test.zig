// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: every flag, repeatable --head, numbers, usage errors
// Flo: feed argv slices > assert Args fields or BadUsage
// I/O: none
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command and every flag" { const argz = [_][]const u8{ "recv", "--src", "github", "--file", "b.bin", "--id", "d1", "--after", "7", "--limit", "5", "--live", "--json", "--conf", "c.json" }; const args = try targ.argsRead(&argz); try std.testing.expectEqualStrings("recv", args.cmdz); try std.testing.expectEqualStrings("github", args.src.?); try std.testing.expectEqualStrings("b.bin", args.file.?); try std.testing.expectEqualStrings("d1", args.idzz.?); try std.testing.expectEqual(@as(u64, 7), args.after); try std.testing.expectEqual(@as(u32, 5), args.limz); try std.testing.expect(args.live and args.json); try std.testing.expectEqualStrings("c.json", args.conf); }
test "--head repeats and keeps order; the cap is 32" { const argz = [_][]const u8{ "recv", "--head", "A: 1", "--head", "B: 2" }; const args = try targ.argsRead(&argz); try std.testing.expectEqual(@as(usize, 2), args.headn); try std.testing.expectEqualStrings("B: 2", args.headz[1]); var many: [2 + 33 * 2][]const u8 = undefined; many[0] = "recv"; var indx: usize = 1; while (indx < many.len - 1) : (indx += 2) { many[indx] = "--head"; many[indx + 1] = "A: 1"; } try std.testing.expectError(error.BadUsage, targ.argsRead(many[0 .. many.len - 1])); }
test "defaults: limit 100, after 0, no flags set" { const args = try targ.argsRead(&.{"outb"}); try std.testing.expectEqual(@as(u32, 100), args.limz); try std.testing.expectEqual(@as(u64, 0), args.after); try std.testing.expect(!args.live and !args.json and args.src == null); }
test "file dash and help switches" { const args = try targ.argsRead(&.{ "recv", "--file", "-", "-h" }); try std.testing.expectEqualStrings("-", args.file.?); try std.testing.expect(args.helz); try std.testing.expect((try targ.argsRead(&.{"--help"})).helz); }
test "usage errors: unknown flag, missing value, second word, bad number, live with dry-run" { const bads = [_][]const []const u8{ &.{ "recv", "--bogus" }, &.{ "recv", "--src" }, &.{ "recv", "--head" }, &.{ "stat", "extra" }, &.{ "recv", "--live", "--dry-run" }, &.{ "outb", "--after", "x" }, &.{ "outb", "--limit", "-1" }, &.{ "outb", "--after" } }; for (bads) |bad| { try std.testing.expectError(error.BadUsage, targ.argsRead(bad)); } }
test "no args gives an empty command" { const args = try targ.argsRead(&.{}); try std.testing.expectEqual(@as(usize, 0), args.cmdz.len); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
