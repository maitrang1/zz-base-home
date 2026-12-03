// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-code-line: required columns of the code file and the usage file
// Flo: header + row text > Cow or Uow, or BadFile
// I/O: in-memory text (tests) > pass or fail
// Run: zig build test -Dfile=ru-code-line-test.zig
// ===================================================================
const std = @import("std"); const cl = @import("ru-code-line.zig");
test "code file: plat, hand and camp are required; codz, pctz and note are optional" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.BadFile, cl.CL.csvHead(aa, "plat,hand")); try std.testing.expectError(error.BadFile, cl.CL.csvHead(aa, "plat,hand,camp,bogus")); const hed = try cl.CL.csvHead(aa, "camp,hand,plat,pctz,codz,note"); const row = try cl.CL.csvRow(aa, "tet26,ann,tiktok,15,KOCANN,\"hi, there\"", hed); try std.testing.expectEqualStrings("tiktok", row.plat); try std.testing.expectEqualStrings("tet26", row.camp); try std.testing.expectEqualStrings("15", row.pctz); try std.testing.expectEqualStrings("KOCANN", row.codz); try std.testing.expectEqualStrings("hi, there", row.note); const jsn = try cl.CL.jsonRow(aa, "{\"plat\":\"tiktok\",\"hand\":\"ann\",\"camp\":\"c\",\"pctz\":10}"); try std.testing.expectEqualStrings("10", jsn.pctz); }
test "usage file: codz, kind and refz are required; qtyz, amnt and time are optional" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.BadFile, cl.UL.csvHead(aa, "codz,kind")); const hed = try cl.UL.csvHead(aa, "codz,kind,refz,qtyz,amnt,time"); const row = try cl.UL.csvRow(aa, "KOCANN,ordr,o1,2,500,2026-12-03", hed); try std.testing.expectEqualStrings("ordr", row.kind); try std.testing.expectEqualStrings("o1", row.refz); try std.testing.expectEqualStrings("500", row.amnt); try std.testing.expectEqualStrings("2026-12-03", row.time); try std.testing.expectError(error.BadRowz, cl.UL.csvRow(aa, "a,b,c,d,e,f,g", hed)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
