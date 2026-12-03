// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-cons-file: read and append the ledger file
// Flo: temp dir > append rows > read back, cap, missing file
// I/O: files in .zig-cache/tmp (tests) > pass or fail
// Run: zig build test -Dfile=st-cons-file-test.zig
// ===================================================================
const std = @import("std"); const file = @import("st-cons-file.zig");
fn dirOf(allo: std.mem.Allocator, tmpz: *std.testing.TmpDir) ![]const u8 { const cwdz = try std.process.currentPathAlloc(std.testing.io, allo); return std.fs.path.join(allo, &.{ cwdz, ".zig-cache", "tmp", &tmpz.sub_path }); }
test "a missing ledger reads as empty" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const dirz = try dirOf(allo, &tmpz); const byte = try file.ledgRead(allo, std.testing.io, dirz, 1 << 20); try std.testing.expectEqual(@as(usize, 0), byte.len); }
test "append adds lines at the end and never overwrites" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const dirz = try dirOf(allo, &tmpz); try file.ledgAppend(allo, std.testing.io, dirz, "one\n"); try file.ledgAppend(allo, std.testing.io, dirz, "two\n"); try file.ledgAppend(allo, std.testing.io, dirz, "three\n"); const byte = try file.ledgRead(allo, std.testing.io, dirz, 1 << 20); try std.testing.expectEqualStrings("one\ntwo\nthree\n", byte); }
test "a ledger over the cap is refused, never read partly" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const dirz = try dirOf(allo, &tmpz); try file.ledgAppend(allo, std.testing.io, dirz, "0123456789\n"); try std.testing.expectError(error.LedgerBad, file.ledgRead(allo, std.testing.io, dirz, 5)); try std.testing.expectEqual(@as(usize, 11), (try file.ledgRead(allo, std.testing.io, dirz, 11)).len); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
