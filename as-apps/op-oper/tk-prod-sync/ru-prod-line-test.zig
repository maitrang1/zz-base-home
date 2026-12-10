// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-prod-line: the two file shapes
// Flo: head + row read
// I/O: in-memory text (tests) > pass or fail
// Run: zig build test -Dfile=ru-prod-line-test.zig
// ===================================================================
const std = @import("std"); const cl = @import("ru-prod-line.zig");
test "product file: shop, skuz, titl, pric and stoc are required; stat and note are optional" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.BadFile, cl.IL.csvHead(aa, "shop,skuz,titl,pric")); try std.testing.expectError(error.BadFile, cl.IL.csvHead(aa, "shop,skuz,titl,pric,stoc,bogus")); const hed = try cl.IL.csvHead(aa, "stoc,pric,titl,skuz,shop,stat,note"); const row = try cl.IL.csvRow(aa, "3,150000,Vios 2019,cars_a,tkvn,hide,keep", hed); try std.testing.expectEqualStrings("cars_a", row.skuz); try std.testing.expectEqualStrings("tkvn", row.shop); try std.testing.expectEqualStrings("150000", row.pric); try std.testing.expectEqualStrings("3", row.stoc); try std.testing.expectEqualStrings("hide", row.stat); const jrow = try cl.IL.jsonRow(aa, "{\"shop\":\"tkvn\",\"skuz\":\"a\",\"titl\":\"t\",\"pric\":\"9\",\"stoc\":\"1\"}"); try std.testing.expectEqualStrings("a", jrow.skuz); try std.testing.expectEqualStrings("", jrow.stat); }
test "receipt file: skuz, kind and refz are required; vers, remo and time are optional" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.BadFile, cl.RL.csvHead(aa, "skuz,kind")); const hed = try cl.RL.csvHead(aa, "skuz,kind,refz,vers,remo,time"); const row = try cl.RL.csvRow(aa, "cars_a,okay,c1,2,7001,2026-12-03", hed); try std.testing.expectEqualStrings("okay", row.kind); try std.testing.expectEqualStrings("2", row.vers); try std.testing.expectEqualStrings("7001", row.remo); try std.testing.expectEqualStrings("2026-12-03", row.time); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
