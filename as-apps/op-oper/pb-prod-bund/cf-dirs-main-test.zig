// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for partner-folder paths
// Flo: conf with partner + niche > dirsOf > expected paths; missing partner or bad niche > typed error
// I/O: Conf > pass or fail
// Run: zig build test -Dfile=cf-dirs-main-test.zig
// ===================================================================
const std = @import("std"); const dirs = @import("cf-dirs-main.zig"); const cfgz = @import("cf-conf-load.zig");
const PART: cfgz.Conf = .{ .data_loca_unix = "~/.zz-base-part", .part_iden = "pa_x1", .part_fold = "a001/b002/c003" };
test "unix paths: Zalo store, niche text DB, our data folder and DB" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const got = try dirs.dirsOf(ar.allocator(), PART, false, "/home/u", "cars"); const sep = std.fs.path.sep_str; const base = "/home/u" ++ sep ++ ".zz-base-part" ++ sep ++ "pn-part-data" ++ sep ++ "a001" ++ sep ++ "b002" ++ sep ++ "c003" ++ sep ++ "pa_x1" ++ sep ++ "APPs-zzOWN.com" ++ sep; try std.testing.expectEqualStrings(base ++ "ch-chat" ++ sep ++ "za-zalo-mess" ++ sep ++ "data" ++ sep ++ "st-mess-rawz.db", got.srcz); try std.testing.expectEqualStrings(base ++ "ai-mind" ++ sep ++ "vi-text-clea" ++ sep ++ "data" ++ sep ++ "te-text-clea-cars.db", got.nicz); try std.testing.expectEqualStrings(base ++ "op-oper" ++ sep ++ "pb-prod-bund" ++ sep ++ "data", got.data); try std.testing.expectEqualStrings(base ++ "op-oper" ++ sep ++ "pb-prod-bund" ++ sep ++ "data" ++ sep ++ "pb-prod-bund-cars.db", got.outz); }
test "no partner = NoPart; bad niche id = BadUsage; ~ with no home = BadConfig" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.NoPart, dirs.dirsOf(aa, .{}, false, "/h", "cars")); try std.testing.expectError(error.BadUsage, dirs.dirsOf(aa, PART, false, "/h", "CARS")); try std.testing.expectError(error.BadUsage, dirs.dirsOf(aa, PART, false, "/h", "")); try std.testing.expectError(error.BadConfig, dirs.dirsOf(aa, PART, false, "", "cars")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
