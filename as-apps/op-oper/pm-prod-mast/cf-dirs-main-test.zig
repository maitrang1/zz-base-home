// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for partner paths: the 3 source DBs, mb's folder and its trash mirror, our folder, DB and photo root, the shared pt-prod-temp DB; refusals
// Flo: Conf + home > dirsOf > exact paths or the typed error
// I/O: none (pure)
// Run: zig build test -Dfile=cf-dirs-main-test.zig
// ===================================================================
const std = @import("std"); const dirs = @import("cf-dirs-main.zig"); const cfgz = @import("cf-conf-load.zig"); const tt = std.testing;
const PART: cfgz.Conf = .{ .data_loca_unix = "~/.zz-base-part", .dele_root_unix = "/trash", .part_iden = "pa_x1", .part_fold = "a001/b002/c003" };
test "unix paths: dd, pb, mb DBs, mb folder + trash mirror, our folder, DB, photo root, shared pt DB" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const got = try dirs.dirsOf(ar.allocator(), PART, false, "/home/u", "cars"); const sep = std.fs.path.sep_str; const tail = "pn-part-data" ++ sep ++ "a001" ++ sep ++ "b002" ++ sep ++ "c003" ++ sep ++ "pa_x1" ++ sep ++ "APPs-zzOWN.com" ++ sep ++ "op-oper" ++ sep; const base = "/home/u" ++ sep ++ ".zz-base-part" ++ sep ++ tail; const ours = base ++ "pm-prod-mast" ++ sep ++ "data";
try tt.expectEqualStrings(base ++ "dd-dupe-find" ++ sep ++ "data" ++ sep ++ "dd-dupe-find-cars.db", got.dupz); try tt.expectEqualStrings(base ++ "pb-prod-bund" ++ sep ++ "data" ++ sep ++ "pb-prod-bund-cars.db", got.bunz); try tt.expectEqualStrings(base ++ "mb-medi-bund" ++ sep ++ "data" ++ sep ++ "mb-medi-bund-cars.db", got.medz); try tt.expectEqualStrings(base ++ "mb-medi-bund" ++ sep ++ "data", got.mbdr);
try tt.expectEqualStrings("/trash" ++ sep ++ tail ++ "mb-medi-bund" ++ sep ++ "data", got.mbtr); try tt.expectEqualStrings(ours, got.data); try tt.expectEqualStrings(ours ++ sep ++ "pm-prod-mast-cars.db", got.outz); try tt.expectEqualStrings(ours ++ sep ++ "cars", got.filz); try tt.expectEqualStrings("/home/u" ++ sep ++ ".zz-base-part" ++ sep ++ "as-apps" ++ sep ++ "op-oper" ++ sep ++ "pt-prod-temp" ++ sep ++ "pt-prod-temp-cars.db", got.spcz); }
test "no partner = NoPart; bad niche id = BadUsage; ~ with no home = BadConfig" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectError(error.NoPart, dirs.dirsOf(aa, .{}, false, "/h", "cars")); try tt.expectError(error.BadUsage, dirs.dirsOf(aa, PART, false, "/h", "CARS")); try tt.expectError(error.BadConfig, dirs.dirsOf(aa, PART, false, "", "cars")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
