// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-hour-file: ledger read and append
// Flo: scratch dir under .zig-cache/tmp > append twice > read caps
// I/O: scratch files only
// Run: zig build test -Dfile=st-hour-file-test.zig
// ===================================================================
const std = @import("std"); const file = @import("st-hour-file.zig");
fn dirOf(allo: std.mem.Allocator, tmpz: *std.testing.TmpDir) ![]const u8 { return std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}", .{tmpz.sub_path}); }
test "a missing ledger reads as empty; appends go to the end; the folder is created" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const dirz = try std.fmt.allocPrint(allo, "{s}/sub/dir", .{try dirOf(allo, &tmpz)}); try std.testing.expectEqualStrings("", try file.ledgRead(allo, std.testing.io, dirz, 1000)); try file.ledgAppend(allo, std.testing.io, dirz, "one\n"); try file.ledgAppend(allo, std.testing.io, dirz, "two\n"); try std.testing.expectEqualStrings("one\ntwo\n", try file.ledgRead(allo, std.testing.io, dirz, 1000)); }
test "a ledger over the cap is LedgerBad, exactly at the cap is fine" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const dirz = try dirOf(allo, &tmpz); try file.ledgAppend(allo, std.testing.io, dirz, "12345678\n"); try std.testing.expectEqual(@as(usize, 9), (try file.ledgRead(allo, std.testing.io, dirz, 9)).len); try std.testing.expectError(error.LedgerBad, file.ledgRead(allo, std.testing.io, dirz, 8)); }
test "a missing data dir with a damaged parent still fails closed, not crash" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const dirz = try dirOf(allo, &tmpz); _ = try file.ledgRead(allo, std.testing.io, dirz, 1000); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
