// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-evnt-body: event id and exact body
// Flo: Code + kind > Evnt
// I/O: in-memory values (tests) > pass or fail
// Run: zig build test -Dfile=ru-evnt-body-test.zig
// ===================================================================
const std = @import("std"); const ebod = @import("ru-evnt-body.zig");
test "id is kind:code and the body is exact JSON" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const evz = try ebod.evntMake(ar.allocator(), ebod.ISSU, .{ .codz = "REFANN", .plat = "direct", .hand = "ann", .camp = "tet26", .rfer = 50000, .refe = 20000, .note = "private note", .stat = "act" }, 1796000000000); try std.testing.expectEqualStrings("refe.code.issu:REFANN", evz.idkz); try std.testing.expectEqualStrings("{\"idkz\":\"refe.code.issu:REFANN\",\"kind\":\"refe.code.issu\",\"codz\":\"REFANN\",\"plat\":\"direct\",\"hand\":\"ann\",\"camp\":\"tet26\",\"rfer\":50000,\"refe\":20000,\"stat\":\"act\",\"timz\":1796000000000}", evz.body); try std.testing.expect(std.mem.indexOf(u8, evz.body, "private") == null); const two = try ebod.evntMake(ar.allocator(), ebod.RETR, .{ .codz = "REFANN", .stat = "ret" }, 1); try std.testing.expectEqualStrings("refe.code.retr:REFANN", two.idkz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
