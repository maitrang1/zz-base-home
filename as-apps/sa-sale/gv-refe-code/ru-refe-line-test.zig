// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-refe-line: required columns of the code file and the usage file
// Flo: header + row text > Cow or Uow, or BadFile
// I/O: in-memory text (tests) > pass or fail
// Run: zig build test -Dfile=ru-refe-line-test.zig
// ===================================================================
const std = @import("std"); const cl = @import("ru-refe-line.zig");
test "code file: plat, hand and camp are required; codz, rfer, refe and note are optional" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.BadFile, cl.CL.csvHead(aa, "plat,hand")); try std.testing.expectError(error.BadFile, cl.CL.csvHead(aa, "plat,hand,camp,bogus")); const hed = try cl.CL.csvHead(aa, "camp,hand,plat,rfer,refe,codz,note"); const row = try cl.CL.csvRow(aa, "tet26,ann,direct,50000,20000,REFANN,\"hi, there\"", hed); try std.testing.expectEqualStrings("direct", row.plat); try std.testing.expectEqualStrings("tet26", row.camp); try std.testing.expectEqualStrings("50000", row.rfer); try std.testing.expectEqualStrings("20000", row.refe); try std.testing.expectEqualStrings("REFANN", row.codz); try std.testing.expectEqualStrings("hi, there", row.note); const jsn = try cl.CL.jsonRow(aa, "{\"plat\":\"direct\",\"hand\":\"ann\",\"camp\":\"c\",\"rfer\":10}"); try std.testing.expectEqualStrings("10", jsn.rfer); }
test "usage file: codz, kind and refz are required; qtyz, amnt and time are optional" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.BadFile, cl.UL.csvHead(aa, "codz,kind")); const hed = try cl.UL.csvHead(aa, "codz,kind,refz,qtyz,amnt,time"); const row = try cl.UL.csvRow(aa, "REFANN,ordr,o1,2,500,2026-12-03", hed); try std.testing.expectEqualStrings("ordr", row.kind); try std.testing.expectEqualStrings("o1", row.refz); try std.testing.expectEqualStrings("500", row.amnt); try std.testing.expectEqualStrings("2026-12-03", row.time); try std.testing.expectError(error.BadRowz, cl.UL.csvRow(aa, "a,b,c,d,e,f,g", hed)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
