// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-flas-line: the two file shapes
// Flo: head + row read
// I/O: in-memory text (tests) > pass or fail
// Run: zig build test -Dfile=ru-flas-line-test.zig
// ===================================================================
const std = @import("std"); const cl = @import("ru-flas-line.zig");
test "deal file: chan, skuz, bpri, dpri, star and endz are required; note is optional" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.BadFile, cl.DL.csvHead(aa, "chan,skuz,bpri,dpri,star")); try std.testing.expectError(error.BadFile, cl.DL.csvHead(aa, "chan,skuz,bpri,dpri,star,endz,bogus")); const hed = try cl.DL.csvHead(aa, "endz,star,dpri,bpri,skuz,chan,note"); const row = try cl.DL.csvRow(aa, "2026-12-10T10:00:00Z,2026-12-10T09:00:00Z,80,100,cars_a,tkvn,hello", hed); try std.testing.expectEqualStrings("cars_a", row.skuz); try std.testing.expectEqualStrings("tkvn", row.chan); try std.testing.expectEqualStrings("80", row.dpri); try std.testing.expectEqualStrings("2026-12-10T09:00:00Z", row.star); try std.testing.expectEqualStrings("hello", row.note); const jrow = try cl.DL.jsonRow(aa, "{\"chan\":\"tkvn\",\"skuz\":\"a\",\"bpri\":\"9\",\"dpri\":\"5\",\"star\":\"1\",\"endz\":\"2\"}"); try std.testing.expectEqualStrings("a", jrow.skuz); try std.testing.expectEqualStrings("", jrow.note); }
test "receipt file: dcod, phas, kind and refz are required; remo and time are optional" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.BadFile, cl.RL.csvHead(aa, "dcod,phas,kind")); const hed = try cl.RL.csvHead(aa, "dcod,phas,kind,refz,remo,time"); const row = try cl.RL.csvRow(aa, "fd1,start,okay,c1,9001,2026-12-03", hed); try std.testing.expectEqualStrings("fd1", row.dcod); try std.testing.expectEqualStrings("start", row.phas); try std.testing.expectEqualStrings("9001", row.remo); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
