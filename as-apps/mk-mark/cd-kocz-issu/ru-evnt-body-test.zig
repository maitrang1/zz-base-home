// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-evnt-body: event id and exact body
// Flo: Code + kind > Evnt
// I/O: in-memory values (tests) > pass or fail
// Run: zig build test -Dfile=ru-evnt-body-test.zig
// ===================================================================
const std = @import("std"); const ebod = @import("ru-evnt-body.zig");
test "id is kind:code and the body is exact JSON" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const evz = try ebod.evntMake(ar.allocator(), ebod.ISSU, .{ .codz = "KOCANN", .plat = "tiktok", .hand = "ann", .camp = "tet26", .pctz = 15, .note = "private note", .stat = "act" }, 1796000000000); try std.testing.expectEqualStrings("kocz.code.issu:KOCANN", evz.idkz); try std.testing.expectEqualStrings("{\"idkz\":\"kocz.code.issu:KOCANN\",\"kind\":\"kocz.code.issu\",\"codz\":\"KOCANN\",\"plat\":\"tiktok\",\"hand\":\"ann\",\"camp\":\"tet26\",\"pctz\":15,\"stat\":\"act\",\"timz\":1796000000000}", evz.body); try std.testing.expect(std.mem.indexOf(u8, evz.body, "private") == null); const two = try ebod.evntMake(ar.allocator(), ebod.RETR, .{ .codz = "KOCANN", .stat = "ret" }, 1); try std.testing.expectEqualStrings("kocz.code.retr:KOCANN", two.idkz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
