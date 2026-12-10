// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for fs-file-atom.zig
// Flo: alias every decl of the source > run its tests
// I/O: fs-file-atom.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("fs-file-atom.zig");
const CF = zsrc.CF;
const cwd = zsrc.cwd;
const exists = zsrc.exists;
const isDir = zsrc.isDir;
const mkdirs = zsrc.mkdirs;
const read = zsrc.read;
const readOpt = zsrc.readOpt;
const writeAtomic = zsrc.writeAtomic;
const writeIfChanged = zsrc.writeIfChanged;
const copy = zsrc.copy;
const size = zsrc.size;
const relSafe = zsrc.relSafe;
const isDevice = zsrc.isDevice;
const under = zsrc.under;
const Item = zsrc.Item;
const itemLess = zsrc.itemLess;
const list = zsrc.list;
const emptyDirs = zsrc.emptyDirs;
const sha256Hex = zsrc.sha256Hex;
const sha256File = zsrc.sha256File;
test "writeAtomic + read + writeIfChanged + copy + list" {
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const io = std.testing.io;
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var rb: [1024]u8 = undefined;
const root = try a.dupe(u8, rb[0..try tmp.dir.realPath(io, &rb)]);
const p = try under(a, root, "x/y/a.txt");
try writeAtomic(io, a, p, "one");
try std.testing.expectEqualStrings("one", try read(io, a, p, 100));
try std.testing.expect(!exists(io, try std.mem.concat(a, u8, &.{ p, ".part" })));
try std.testing.expect(!try writeIfChanged(io, a, p, "one"));
try std.testing.expect(try writeIfChanged(io, a, p, "two"));
try copy(io, a, p, try under(a, root, "b.txt"));
try std.testing.expectEqual(@as(?[]u8, null), try readOpt(io, a, try under(a, root, "none"), 10));
try writeAtomic(io, a, try under(a, root, "skipme/z.txt"), "z");
const l = try list(io, a, root, &.{"skipme"});
try std.testing.expectEqual(@as(usize, 2), l.len);
try std.testing.expectEqualStrings("b.txt", l[0].rel);
try std.testing.expectEqualStrings("x/y/a.txt", l[1].rel);
try std.testing.expectEqual(@as(u64, 3), l[1].size);
}
test "emptyDirs lists the top-most folders without files" {
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const io = std.testing.io;
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var rb: [1024]u8 = undefined;
const root = try a.dupe(u8, rb[0..try tmp.dir.realPath(io, &rb)]);
try writeAtomic(io, a, try under(a, root, "keep/sub/a.txt"), "a");
try mkdirs(io, try under(a, root, "old/x/y"));
try mkdirs(io, try under(a, root, "keep/none"));
try mkdirs(io, try under(a, root, ".wrangler/z"));
const e = try emptyDirs(io, a, root, &.{".wrangler"});
try std.testing.expectEqual(@as(usize, 2), e.len);
try std.testing.expectEqualStrings("keep/none", e[0]);
try std.testing.expectEqualStrings("old", e[1]);
}
test "relSafe refuses escapes, devices and Windows-only bad names" {
try std.testing.expect(relSafe("posts/a/index.md"));
try std.testing.expect(!relSafe("../x"));
try std.testing.expect(!relSafe("a/./b"));
try std.testing.expect(!relSafe("a/.. /b"));
try std.testing.expect(!relSafe("/etc/x"));
try std.testing.expect(!relSafe("c:/x"));
try std.testing.expect(!relSafe("a\\b"));
try std.testing.expect(!relSafe("a//b"));
try std.testing.expect(!relSafe("a/b."));
try std.testing.expect(relSafe(".secrets-not/x"));
}
test "device names are never a safe path or name" {
try std.testing.expect(!relSafe("blogs/con/index.html"));
try std.testing.expect(!relSafe("media/NUL.jpg"));
try std.testing.expect(!relSafe("lpt1"));
try std.testing.expect(relSafe("media/console.jpg") and relSafe("com10/a") and relSafe("blogs/con-sale/index.html"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
