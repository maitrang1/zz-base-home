// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for command line parsing
// Flo: build inputs > call > assert
// I/O: fixed inputs (tests) > pass or fail
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig"); const T = std.testing;
test "grou with lists, repeated and comma separated" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const got = try targ.argsRead(aren.allocator(), &.{ "grou", "--part", "pa_x", "--text", "t.txt", "--medi", "a.jpg, b.jpg", "--medi", "c.mp4", "--tags", "hcm,hn", "--again", "--live" }); try T.expectEqualStrings("grou", got.cmdz); try T.expectEqual(@as(usize, 3), got.medi.len); try T.expectEqualStrings("b.jpg", got.medi[1]); try T.expectEqual(@as(usize, 2), got.tags.len); try T.expect(got.live and got.again); }
test "unknown flag, missing value, two words, dry plus live are refused" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const alo = aren.allocator(); for ([_][]const []const u8{ &.{ "grou", "--nope" }, &.{ "grou", "--part" }, &.{ "grou", "--part", "--live" }, &.{ "grou", "extra" }, &.{ "grou", "--live", "--dry-run" } }) |argv| try T.expectError(error.BadUsage, targ.argsRead(alo, argv)); }
test "mess takes --to and --stranger" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const got = try targ.argsRead(aren.allocator(), &.{ "mess", "--part", "pa_x", "--to", "Chi Lan", "--stranger" }); try T.expectEqualStrings("Chi Lan", got.to); try T.expect(got.stran and !got.live); try T.expectError(error.BadUsage, targ.argsRead(aren.allocator(), &.{ "mess", "--to" })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
