// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for atomic write and small read
// ===================================================================
const std = @import("std"); const atom = @import("ut-file-atom.zig"); const fixt = @import("te-trac-fixt.zig");
test "atomWrit writes then rename leaves final file, no .part" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const dirz = try fixt.dirOf(allo, &tmpz); const path = try std.fmt.allocPrint(allo, "{s}/out.txt", .{dirz}); try atom.atomWrit(allo, std.testing.io, path, "hello"); try std.testing.expect(fixt.haveFile(allo, dirz, "out.txt")); try std.testing.expect(!fixt.haveFile(allo, dirz, "out.txt.part")); }
test "readSmal returns bytes, missing file returns null" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const dirz = try fixt.dirOf(allo, &tmpz); try fixt.writTxt(allo, dirz, "a.txt", "xyz"); const path = try std.fmt.allocPrint(allo, "{s}/a.txt", .{dirz}); const have = atom.readSmal(allo, std.testing.io, path, 64); try std.testing.expectEqualStrings("xyz", have.?); const miss = atom.readSmal(allo, std.testing.io, try std.fmt.allocPrint(allo, "{s}/no.txt", .{dirz}), 64); try std.testing.expect(miss == null); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
