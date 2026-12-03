// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-ordr-line: the order and tracking file columns
// Flo: header text > OL and TL > assert required columns and one row each
// I/O: in-memory text (tests) > pass or fail
// ===================================================================
const std = @import("std"); const ol = @import("ru-ordr-line.zig");
test "order file: plat, hand and sku are required; all other columns are optional" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.BadFile, ol.OL.csvHead(aa, "plat,hand")); try std.testing.expectError(error.BadFile, ol.OL.csvHead(aa, "plat,hand,sku,bogus")); const hed = try ol.OL.csvHead(aa, "sku,hand,plat,qtyz,costz,rond,name,phon,addr,carr,trak,note,refz"); const row = try ol.OL.csvRow(aa, "s1,ann,tiktok,2,100,r2,Ann,0901,1 A St,ghn,T1234,hi,x:1", hed); try std.testing.expectEqualStrings("tiktok", row.plat); try std.testing.expectEqualStrings("2", row.qtyz); try std.testing.expectEqualStrings("x:1", row.refz); try std.testing.expectEqualStrings("1 A St", row.addr); }
test "tracking file: stat is required; ordr or refz picks the order" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.BadFile, ol.TL.csvHead(aa, "ordr,carr")); const hed = try ol.TL.csvHead(aa, "ordr,stat,trak,time"); const row = try ol.TL.csvRow(aa, "12,dlvd,T1,2026-12-03", hed); try std.testing.expectEqualStrings("12", row.ordr); try std.testing.expectEqualStrings("dlvd", row.stat); try std.testing.expectEqualStrings("2026-12-03", row.time); const jsn = try ol.TL.jsonRow(aa, "{\"refz\":\"x:1\",\"stat\":\"ship\",\"carr\":\"ghn\",\"trak\":\"GH1234\"}"); try std.testing.expectEqualStrings("x:1", jsn.refz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
