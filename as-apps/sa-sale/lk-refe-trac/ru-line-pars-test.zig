// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the generic CSV/JSONL line reader
// ===================================================================
const std = @import("std"); const lpar = @import("ru-line-pars.zig");
const Row = struct { aaaa: []const u8 = "", bbbb: []const u8 = "" };
const L = lpar.Liner(Row, &.{"aaaa"});
test "csvSplit plain and quoted fields" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const flds = try lpar.csvSplit(allo, "a,b,c"); try std.testing.expectEqual(@as(usize, 3), flds.len); const qflds = try lpar.csvSplit(allo, "\"a,b\",c"); try std.testing.expectEqualStrings("a,b", qflds[0]); try std.testing.expectEqualStrings("c", qflds[1]); }
test "csvSplit unterminated quote errors" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); try std.testing.expectError(error.BadRowz, lpar.csvSplit(ar.allocator(), "\"a,b")); }
test "fmtzFrom explicit and by extension" { try std.testing.expectEqual(lpar.Fmtz.csv, try lpar.fmtzFrom("csv", "x")); try std.testing.expectEqual(lpar.Fmtz.jsonl, try lpar.fmtzFrom("", "x.jsonl")); try std.testing.expectEqual(lpar.Fmtz.csv, try lpar.fmtzFrom("", "x.csv")); try std.testing.expectError(error.BadUsage, lpar.fmtzFrom("", "x.txt")); try std.testing.expectError(error.BadUsage, lpar.fmtzFrom("bogus", "x")); }
test "csvHead unknown column errors, missing required errors" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); try std.testing.expectError(error.BadFile, L.csvHead(allo, "aaaa,zzzz")); try std.testing.expectError(error.BadFile, L.csvHead(allo, "bbbb")); const cols = try L.csvHead(allo, "aaaa,bbbb"); try std.testing.expectEqual(@as(usize, 2), cols.cntz); }
test "csvRow and jsonRow fill the struct" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const cols = try L.csvHead(allo, "aaaa,bbbb"); const row = try L.csvRow(allo, "1,2", cols); try std.testing.expectEqualStrings("1", row.aaaa); try std.testing.expectEqualStrings("2", row.bbbb); const jrow = try L.jsonRow(allo, "{\"aaaa\":\"x\",\"bbbb\":5}"); try std.testing.expectEqualStrings("x", jrow.aaaa); try std.testing.expectEqualStrings("5", jrow.bbbb); }
test "jsonRow unknown key errors, not object errors" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); try std.testing.expectError(error.BadRowz, L.jsonRow(allo, "{\"zzzz\":1}")); try std.testing.expectError(error.BadRowz, L.jsonRow(allo, "[1,2]")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
