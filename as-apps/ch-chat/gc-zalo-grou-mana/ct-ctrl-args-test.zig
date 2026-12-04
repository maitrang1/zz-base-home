// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: every flag, bad input, defaults
// Flo: argv lists > argsRead > assert fields or BadUsage
// I/O: string lists (tests) > pass or fail
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig"); const T = std.testing;
test "every flag lands in its field" { const args = try targ.argsRead(&.{ "grup", "--gid", "g1", "--name", "Thợ HN", "--audi", "work", "--acct", "shop1", "--rule", "-- be kind", "--stat", "paus", "--who", "Lan", "--want", "in", "--have", "out", "--pid", "p1", "--text", "hi", "--when", "1796000000000", "--kind", "redo", "--file", "f", "--at", "1796000000001", "--after", "7", "--limit", "9", "--days", "30", "--json", "--live", "--conf", "x.json" });
try T.expectEqualStrings("grup", args.cmdz); try T.expectEqualStrings("g1", args.gidz.?); try T.expectEqualStrings("Thợ HN", args.name.?); try T.expectEqualStrings("work", args.audi.?); try T.expectEqualStrings("shop1", args.acct.?); try T.expectEqualStrings("-- be kind", args.rule.?); try T.expectEqualStrings("paus", args.stat.?); try T.expectEqualStrings("Lan", args.whoz.?); try T.expectEqualStrings("in", args.want.?); try T.expectEqualStrings("out", args.have.?); try T.expectEqualStrings("p1", args.pidz.?); try T.expectEqualStrings("hi", args.text.?); try T.expectEqual(@as(i64, 1796000000000), args.when.?); try T.expectEqualStrings("redo", args.kind.?); try T.expectEqualStrings("f", args.file.?); try T.expectEqual(@as(i64, 1796000000001), args.atzz.?); try T.expectEqual(@as(i64, 7), args.afte); try T.expectEqual(@as(u32, 9), args.limz.?); try T.expectEqual(@as(u32, 30), args.days.?); try T.expect(args.json and args.live); try T.expectEqualStrings("x.json", args.conf); }
test "bad input is BadUsage" { const bads = [_][]const []const u8{ &.{ "stat", "--bogus" }, &.{ "grup", "--gid" }, &.{ "post", "--when", "x" }, &.{ "post", "--when", "-5" }, &.{ "push", "--limit", "-1" }, &.{ "stat", "list" }, &.{ "grup", "--dry-run", "--live" }, &.{ "purg", "--days", "-1" } }; for (bads) |argv| try T.expectError(error.BadUsage, targ.argsRead(argv)); }
test "no flags: defaults, -h is help" { const args = try targ.argsRead(&.{"list"}); try T.expect(!args.live and !args.json and args.kind == null and args.gidz == null and args.when == null); try T.expect((try targ.argsRead(&.{"-h"})).helz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
