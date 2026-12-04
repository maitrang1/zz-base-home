// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ut-file-atom: atomic write, replace, small read
// Flo: scratch dir > write twice > read back > temp file gone
// I/O: scratch dirs only > pass or fail
// Run: zig build test -Dfile=ut-file-atom-test.zig
// ===================================================================
const std = @import("std"); const atom = @import("ut-file-atom.zig");
const allo = std.testing.allocator;
test "write, replace, read back; no temp file is left" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); const path = try std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}/a.txt", .{tmpz.sub_path}); defer allo.free(path); try atom.atomWrit(allo, std.testing.io, path, "one"); try atom.atomWrit(allo, std.testing.io, path, "two2"); const back = atom.readSmal(allo, std.testing.io, path, 64).?; defer allo.free(back); try std.testing.expectEqualStrings("two2", back); const part = try std.fmt.allocPrint(allo, "{s}.part", .{path}); defer allo.free(part); try std.testing.expectError(error.FileNotFound, std.Io.Dir.cwd().statFile(std.testing.io, part, .{})); }
test "read of a missing or too big file is null" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); const path = try std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}/b.txt", .{tmpz.sub_path}); defer allo.free(path); try std.testing.expect(atom.readSmal(allo, std.testing.io, path, 64) == null); try atom.atomWrit(allo, std.testing.io, path, "0123456789"); try std.testing.expect(atom.readSmal(allo, std.testing.io, path, 4) == null); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
