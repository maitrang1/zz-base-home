// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for partner paths: the de-desc-gene DB, our folder and DB; refusals
// Flo: Conf + home > dirsOf > exact paths or the typed error
// I/O: none (pure)
// Run: zig build test -Dfile=cf-dirs-main-test.zig
// ===================================================================
const std = @import("std"); const dirs = @import("cf-dirs-main.zig"); const cfgz = @import("cf-conf-load.zig"); const tt = std.testing;
const PART: cfgz.Conf = .{ .data_loca_unix = "~/.zz-base-part", .part_iden = "pa_x1", .part_fold = "a001/b002/c003" };
test "unix paths: de DB, our folder and DB" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const got = try dirs.dirsOf(ar.allocator(), PART, false, "/home/u", "cars"); const sep = std.fs.path.sep_str; const base = "/home/u" ++ sep ++ ".zz-base-part" ++ sep ++ "pn-part-data" ++ sep ++ "a001" ++ sep ++ "b002" ++ sep ++ "c003" ++ sep ++ "pa_x1" ++ sep ++ "APPs-zzOWN.com" ++ sep; const ours = base ++ "mk-mark" ++ sep ++ "pq-prod-queu" ++ sep ++ "data";
try tt.expectEqualStrings(base ++ "dc-docs" ++ sep ++ "de-desc-gene" ++ sep ++ "data" ++ sep ++ "de-desc-gene-cars.db", got.copz); try tt.expectEqualStrings(ours, got.data); try tt.expectEqualStrings(ours ++ sep ++ "pq-prod-queu-cars.db", got.outz); }
test "no partner = NoPart; bad niche id = BadUsage; ~ with no home = BadConfig" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectError(error.NoPart, dirs.dirsOf(aa, .{}, false, "/h", "cars")); try tt.expectError(error.BadUsage, dirs.dirsOf(aa, PART, false, "/h", "CARS")); try tt.expectError(error.BadConfig, dirs.dirsOf(aa, PART, false, "", "cars")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
