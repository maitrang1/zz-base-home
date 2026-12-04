// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: flags, values, numbers, unknown words, dry+live
// Flo: argv slices > argsRead > assert Args or BadUsage
// I/O: strings (tests) > pass or fail
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig"); const T = std.testing;
test "every flag lands in its field" { const args = try targ.argsRead(&.{ "add", "--kind", "revi", "--chan", "gbiz", "--cid", "r1", "--evid", "e1", "--text", "-- great!", "--star", "4", "--ctx", "c", "--owner", "ana", "--file", "f", "--at", "1796000000000", "--after", "7", "--limit", "9", "--days", "30", "--json", "--live", "--conf", "x.json" }); try T.expectEqualStrings("add", args.cmdz); try T.expectEqualStrings("revi", args.kind.?); try T.expectEqualStrings("gbiz", args.chan.?); try T.expectEqualStrings("r1", args.cidz.?); try T.expectEqualStrings("e1", args.evid.?); try T.expectEqualStrings("-- great!", args.text.?); try T.expectEqual(@as(u8, 4), args.star.?); try T.expectEqualStrings("c", args.ctxz.?); try T.expectEqualStrings("ana", args.ownr.?); try T.expectEqualStrings("f", args.file.?); try T.expectEqual(@as(i64, 1796000000000), args.atzz.?); try T.expectEqual(@as(i64, 7), args.afte); try T.expectEqual(@as(u32, 9), args.limz.?); try T.expectEqual(@as(u32, 30), args.days.?); try T.expect(args.json and args.live); try T.expectEqualStrings("x.json", args.conf); }
test "bad input is BadUsage" { const bads = [_][]const []const u8{ &.{ "stat", "--bogus" }, &.{ "add", "--evid" }, &.{ "add", "--star", "x" }, &.{ "add", "--star", "300" }, &.{ "add", "--at", "-5" }, &.{ "stat", "list" }, &.{ "add", "--dry-run", "--live" }, &.{ "purg", "--days", "-1" } }; for (bads) |argv| try T.expectError(error.BadUsage, targ.argsRead(argv)); }
test "no flags: defaults, -h is help" { const args = try targ.argsRead(&.{"list"}); try T.expect(!args.live and !args.json and args.kind == null and args.star == null); try T.expect((try targ.argsRead(&.{"-h"})).helz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
