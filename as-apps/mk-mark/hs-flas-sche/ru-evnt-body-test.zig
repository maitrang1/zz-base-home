// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-evnt-body: event id and exact body
// Flo: Deal + kind > Evnt
// I/O: in-memory values (tests) > pass or fail
// Run: zig build test -Dfile=ru-evnt-body-test.zig
// ===================================================================
const std = @import("std"); const ebod = @import("ru-evnt-body.zig");
test "id is kind:dcod and the body is exact JSON without the note" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const evz = try ebod.evntMake(ar.allocator(), ebod.START, .{ .dcod = "fd7", .skuz = "cars_a", .chan = "tkvn", .bpri = 450, .dpri = 400, .star = 1000, .endz = 2000, .note = "private note", .stat = "live" }, 1796000000000); try std.testing.expectEqualStrings("hsfs.deal.start:fd7", evz.idkz); try std.testing.expectEqualStrings("{\"idkz\":\"hsfs.deal.start:fd7\",\"kind\":\"hsfs.deal.start\",\"dcod\":\"fd7\",\"skuz\":\"cars_a\",\"chan\":\"tkvn\",\"bpri\":450,\"dpri\":400,\"star\":1000,\"endz\":2000,\"stat\":\"live\",\"timz\":1796000000000}", evz.body); try std.testing.expect(std.mem.indexOf(u8, evz.body, "private") == null); const two = try ebod.evntMake(ar.allocator(), ebod.STOP, .{ .dcod = "fd7", .stat = "done" }, 1); try std.testing.expectEqualStrings("hsfs.deal.stop:fd7", two.idkz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
