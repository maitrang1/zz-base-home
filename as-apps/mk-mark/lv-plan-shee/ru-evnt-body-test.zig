// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-evnt-body.zig
// Flo: one exact body per kind; ids are unique per fact; the note never leaks
// I/O: none
// Run: zig build test -Dfile=ru-evnt-body-test.zig
// ===================================================================
const std = @import("std"); const ebod = @import("ru-evnt-body.zig"); const type3 = @import("st-plan-type.zig");
const SES: type3.Sess = .{ .scod = "ls7", .host = "linh", .chan = "tkvn", .titl = "Night sale", .star = 1000, .endz = 2000, .note = "private note", .stat = "live" };
test "start and stop: id is kind:scod and the body is exact JSON without the note" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const evz = try ebod.evntMake(ar.allocator(), ebod.START, SES, 1796000000000); try std.testing.expectEqualStrings("lvps.sess.start:ls7", evz.idkz); try std.testing.expectEqualStrings("{\"idkz\":\"lvps.sess.start:ls7\",\"kind\":\"lvps.sess.start\",\"scod\":\"ls7\",\"host\":\"linh\",\"chan\":\"tkvn\",\"titl\":\"Night sale\",\"star\":1000,\"endz\":2000,\"stat\":\"live\",\"lead\":0,\"ordz\":0,\"skuz\":\"\",\"offs\":0,\"scrp\":\"\",\"timz\":1796000000000}", evz.body); try std.testing.expect(std.mem.indexOf(u8, evz.body, "private") == null); const two = try ebod.evntMake(ar.allocator(), ebod.STOP, SES, 1); try std.testing.expectEqualStrings("lvps.sess.stop:ls7", two.idkz); }
test "remind id carries the lead; pin id carries the order and the body carries the script" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); const rem = try ebod.evntRemi(aa, SES, 10, 5); try std.testing.expectEqualStrings("lvps.sess.remind:ls7:10", rem.idkz); try std.testing.expect(std.mem.indexOf(u8, rem.body, "\"lead\":10") != null); const pin = try ebod.evntPin(aa, SES, .{ .ordz = 3, .skuz = "cars_a", .offs = 15, .scrp = "say price" }, 5); try std.testing.expectEqualStrings("lvps.pin.show:ls7:3", pin.idkz); try std.testing.expect(std.mem.indexOf(u8, pin.body, "\"scrp\":\"say price\"") != null); try std.testing.expect(std.mem.indexOf(u8, pin.body, "\"offs\":15") != null); try std.testing.expect(std.mem.indexOf(u8, pin.body, "private") == null); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
