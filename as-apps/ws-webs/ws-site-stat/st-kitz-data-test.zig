// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for st-kitz-data.zig
// Flo: alias every decl of the source > run its tests
// I/O: st-kitz-data.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("st-kitz-data.zig");
const fa = zsrc.fa;
const Entry = zsrc.Entry;
const e = zsrc.e;
const FILES = zsrc.FILES;
const STARTERS = zsrc.STARTERS;
const get = zsrc.get;
const list = zsrc.list;
const isStarter = zsrc.isStarter;
test "every file under kit/ is in the table, and every row exists" {
const io = std.testing.io;
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
if (!fa.isDir(io, "kit")) return error.SkipZigTest;
const disk = try fa.list(io, a, "kit", &.{});
for (disk) |it| {
var found = false;
for (FILES) |f| if (std.mem.eql(u8, f.rel, it.rel)) {
found = true;
};
if (!found) std.debug.panic("kit file missing from kit-data.FILES: {s}", .{it.rel});
}
try std.testing.expectEqual(disk.len, FILES.len);
const st = try list(io, a, "", "starters/blank/");
try std.testing.expect(st.len >= 4);
try std.testing.expectEqualStrings("404.md", std.fs.path.basename(st[0].rel));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
