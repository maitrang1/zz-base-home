// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the tool runner
// Flo: build inputs > call > assert
// I/O: fixed inputs (tests) > pass or fail
// Run: zig build test -Dfile=ru-post-runz-test.zig
// ===================================================================
const std = @import("std"); const tool = @import("ru-post-runz.zig"); const T = std.testing; const builtin = @import("builtin");
test "slots are whole words; extra words follow" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const got = try tool.argvOf(aren.allocator(), "za", &.{ "send", "{name}", "{text}", "--acct", "{acct}", "x{name}" }, &.{"--again"}, .{ .name = "My group", .text = "a \"b\"", .acct = "main" }); try T.expectEqual(@as(usize, 8), got.len); try T.expectEqualStrings("My group", got[2]); try T.expectEqualStrings("a \"b\"", got[3]); try T.expectEqualStrings("x{name}", got[6]); try T.expectEqualStrings("--again", got[7]); }
test "skip is read from the reply, not from the exit code" { try T.expect(tool.skipIn("{\"sent\":0,\"skip\":1}")); try T.expect(!tool.skipIn("{\"skip\":0}")); try T.expect(!tool.skipIn("no such chat")); }
test "exit code comes back; a missing tool is -1" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const alo = aren.allocator(); const argv: []const []const u8 = if (builtin.os.tag == .windows) &.{ "cmd.exe", "/c", "exit 3" } else &.{ "sh", "-c", "exit 3" }; try T.expectEqual(@as(i64, 3), tool.exitOf(alo, T.io, 30, argv)); try T.expectEqual(@as(i64, -1), tool.exitOf(alo, T.io, 30, &.{"no-such-tool-zz"})); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
