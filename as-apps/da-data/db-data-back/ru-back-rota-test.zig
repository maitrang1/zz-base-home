// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the rotation helpers: set names, newest-first list, today added once, sets past keep, trash target inside and outside the data root
// Flo: inputs > helper > expected names and paths
// I/O: pure, no files
// Run: zig build test -Dfile=ru-back-rota-test.zig
// ===================================================================
const std = @import("std"); const ro = @import("ru-back-rota.zig"); const tt = std.testing; const eq = tt.expectEqual;
const sep = std.fs.path.sep_str;
test "set names are 6 digits only" { try tt.expect(ro.setName("261130")); for ([_][]const u8{ "26113", "2611300", "26113a", "", "back" }) |one| try tt.expect(!ro.setName(one)); }
test "today is added once, newest first; oldSets keeps N" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const sets = [_][]const u8{ "261103", "261101" }; const all = try ro.withToday(aa, &sets, "261130", true); try eq(@as(usize, 3), all.len); try tt.expectEqualStrings("261130", all[0]); try eq(@as(usize, 3), (try ro.withToday(aa, all, "261130", true)).len); try eq(@as(usize, 2), (try ro.withToday(aa, &sets, "261130", false)).len);
const old = ro.oldSets(all, 2); try eq(@as(usize, 1), old.len); try tt.expectEqualStrings("261101", old[0]); try eq(@as(usize, 0), ro.oldSets(all, 3).len); try eq(@as(usize, 0), ro.oldSets(&.{}, 1).len); }
test "trash target keeps the path under the data root, else uses the backup folder name" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const tena = "r" ++ sep ++ ".part"; const back = tena ++ sep ++ "as" ++ sep ++ "back"; try tt.expectEqualStrings("t" ++ sep ++ ".part" ++ sep ++ "as" ++ sep ++ "back" ++ sep ++ "261101", try ro.trshFor(aa, "t", tena, back, "261101")); try tt.expectEqualStrings("t" ++ sep ++ "bk" ++ sep ++ "261101", try ro.trshFor(aa, "t", tena, "x" ++ sep ++ "bk", "261101")); try tt.expectEqualStrings("t" ++ sep ++ "back-2" ++ sep ++ "261101", try ro.trshFor(aa, "t", tena, tena ++ "x" ++ sep ++ "back-2", "261101")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
