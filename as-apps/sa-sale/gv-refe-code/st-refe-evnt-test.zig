// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-refe-evnt: unique id, order, mark sent
// Flo: memory db > add and read events > assert
// I/O: memory db only (tests) > pass or fail
// Run: zig build test -Dfile=st-refe-evnt-test.zig
// ===================================================================
const std = @import("std"); const fixt = @import("te-refe-fixt.zig"); const evnt = @import("st-refe-evnt.zig");
const allo = std.testing.allocator;
test "event: one row per id, pending in order, mark sent up to a sequence" { var dbzz = try fixt.memo(allo); defer dbzz.close(); var ar = std.heap.ArenaAllocator.init(allo); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expect(try evnt.add(&dbzz, "k1", "refe.code.issu", "{\"a\":1}", fixt.BASE)); try std.testing.expect(!try evnt.add(&dbzz, "k1", "refe.code.issu", "{\"a\":2}", fixt.BASE)); try std.testing.expect(try evnt.add(&dbzz, "k2", "refe.code.retr", "{}", fixt.BASE)); try std.testing.expect(try evnt.add(&dbzz, "k3", "refe.code.issu", "{}", fixt.BASE)); const pen = try evnt.pending(&dbzz, aa, 10); try std.testing.expectEqual(@as(usize, 3), pen.len); try std.testing.expectEqualStrings("k1", pen[0].idkz); try std.testing.expectEqualStrings("{\"a\":1}", pen[0].body); try std.testing.expectEqualStrings("refe.code.retr", pen[1].kind); const lim = try evnt.pending(&dbzz, aa, 2); try std.testing.expectEqual(@as(usize, 2), lim.len); try std.testing.expectEqual(@as(i64, 2), try evnt.markSent(&dbzz, pen[1].seqz)); const cnt = try evnt.counts(&dbzz); try std.testing.expectEqual(@as(i64, 1), cnt.pend); try std.testing.expectEqual(@as(i64, 2), cnt.sent); try std.testing.expectEqual(@as(i64, 0), try evnt.markSent(&dbzz, pen[1].seqz)); const rest = try evnt.pending(&dbzz, aa, 10); try std.testing.expectEqual(@as(usize, 1), rest.len); try std.testing.expectEqualStrings("k3", rest[0].idkz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
