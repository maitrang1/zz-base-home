// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the shared niche paths: unix and windows roots, ~ expansion, bad niche id
// Flo: Conf + OS flag + home + niche > dirsOf > Dirs or error
// I/O: none (pure)
// Run: zig build test -Dfile=cf-dirs-main-test.zig
// ===================================================================
const std = @import("std"); const dirs = @import("cf-dirs-main.zig");
test "unix: ~ expanded, as-apps/op-oper/pt-prod-temp, one DB per niche, no partner folder" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const got = try dirs.dirsOf(ar.allocator(), .{}, false, "/home/u", "cars"); const sep = std.fs.path.sep_str; const data = "/home/u" ++ sep ++ ".zz-base-part" ++ sep ++ "as-apps" ++ sep ++ "op-oper" ++ sep ++ "pt-prod-temp"; try std.testing.expectEqualStrings(data, got.data); try std.testing.expectEqualStrings(data ++ sep ++ "pt-prod-temp-cars.db", got.outz); }
test "windows root as written; bad niche id = BadUsage; ~ with no home = BadConfig" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); const got = try dirs.dirsOf(aa, .{ .data_loca_wind = "D:\\data" }, true, "", "bike"); try std.testing.expect(std.mem.startsWith(u8, got.outz, "D:\\data")); try std.testing.expect(std.mem.endsWith(u8, got.outz, "pt-prod-temp-bike.db")); try std.testing.expectError(error.BadUsage, dirs.dirsOf(aa, .{}, false, "/h", "CARS")); try std.testing.expectError(error.BadConfig, dirs.dirsOf(aa, .{}, false, "", "cars")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
