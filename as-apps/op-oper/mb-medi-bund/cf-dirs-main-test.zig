// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for partner paths: pb DB, Zalo store, our data folder, DB and media root
// Flo: Conf + home + niche > dirsOf > expected joined paths or typed errors
// I/O: pure, no disk
// Run: zig build test -Dfile=cf-dirs-main-test.zig
// ===================================================================
const std = @import("std"); const dirs = @import("cf-dirs-main.zig"); const cfgz = @import("cf-conf-load.zig");
const PART: cfgz.Conf = .{ .data_loca_unix = "~/.zz-base-part", .part_iden = "pa_x1", .part_fold = "a001/b002/c003" };
test "unix paths: pb DB, Zalo store, our data folder, DB and media root" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const got = try dirs.dirsOf(ar.allocator(), PART, false, "/home/u", "cars"); const sep = std.fs.path.sep_str; const base = "/home/u" ++ sep ++ ".zz-base-part" ++ sep ++ "pn-part-data" ++ sep ++ "a001" ++ sep ++ "b002" ++ sep ++ "c003" ++ sep ++ "pa_x1" ++ sep ++ "APPs-zzOWN.com" ++ sep; const ours = base ++ "op-oper" ++ sep ++ "mb-medi-bund" ++ sep ++ "data";
try std.testing.expectEqualStrings(base ++ "op-oper" ++ sep ++ "pb-prod-bund" ++ sep ++ "data" ++ sep ++ "pb-prod-bund-cars.db", got.bunz); try std.testing.expectEqualStrings(base ++ "ch-chat" ++ sep ++ "za-zalo-mess" ++ sep ++ "data" ++ sep ++ "st-mess-rawz.db", got.srcz); try std.testing.expectEqualStrings(ours, got.data); try std.testing.expectEqualStrings(ours ++ sep ++ "mb-medi-bund-cars.db", got.outz); try std.testing.expectEqualStrings(ours ++ sep ++ "cars", got.filz); }
test "trash path: the same partner and app path under dele_root (files keep their path)" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); var conf = PART; conf.dele_root_unix = "~/zz-dele-auto"; const got = try dirs.dirsOf(ar.allocator(), conf, false, "/home/u", "cars"); const sep = std.fs.path.sep_str;
try std.testing.expectEqualStrings("/home/u" ++ sep ++ "zz-dele-auto" ++ sep ++ "pn-part-data" ++ sep ++ "a001" ++ sep ++ "b002" ++ sep ++ "c003" ++ sep ++ "pa_x1" ++ sep ++ "APPs-zzOWN.com" ++ sep ++ "op-oper" ++ sep ++ "mb-medi-bund" ++ sep ++ "data", got.trsh); }
test "no partner = NoPart; bad niche id = BadUsage; ~ with no home = BadConfig" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.NoPart, dirs.dirsOf(aa, .{}, false, "/h", "cars")); try std.testing.expectError(error.BadUsage, dirs.dirsOf(aa, PART, false, "/h", "CARS")); try std.testing.expectError(error.BadConfig, dirs.dirsOf(aa, PART, false, "", "cars")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
