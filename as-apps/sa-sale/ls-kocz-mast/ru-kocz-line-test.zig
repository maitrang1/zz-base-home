// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-kocz-line: required columns, every optional column, JSONL rows
// Flo: header + row text > Liner > assert fields or errors
// I/O: none
// Run: zig build test -Dfile=ru-kocz-line-test.zig
// ===================================================================
const std = @import("std"); const kl = @import("ru-kocz-line.zig");
test "creator header needs plat and hand; every column maps" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.BadFile, kl.KL.csvHead(aa, "plat,name")); const cols = try kl.KL.csvHead(aa, "plat,hand,name,kind,tier,agen,tags,foll,link,stat,note"); const raw = try kl.KL.csvRow(aa, "tiktok,ann,Ann,koc,nano,MCN A,genz,500,https://x.y,shor,hi", cols); try std.testing.expectEqualStrings("MCN A", raw.agen); try std.testing.expectEqualStrings("500", raw.foll); try std.testing.expectEqualStrings("shor", raw.stat); try std.testing.expectEqualStrings("hi", raw.note); }
test "deal header needs plat, hand and camp; JSONL numbers become text" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.BadFile, kl.DL.csvHead(aa, "plat,hand,fee")); _ = try kl.DL.csvHead(aa, "plat,hand,camp,kind,star,endd,fee,dlvr,stat,note"); const raw = try kl.DL.jsonRow(aa, "{\"plat\":\"tiktok\",\"hand\":\"ann\",\"camp\":\"tet26\",\"fee\":3000000,\"dlvr\":2}"); try std.testing.expectEqualStrings("3000000", raw.fee); try std.testing.expectEqualStrings("2", raw.dlvr); try std.testing.expectError(error.BadRowz, kl.DL.jsonRow(aa, "{\"bogus\":1}")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
