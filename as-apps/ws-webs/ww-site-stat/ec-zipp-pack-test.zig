// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ec-zipp-pack.zig
// Flo: alias every decl of the source > run its tests
// I/O: ec-zipp-pack.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ec-zipp-pack.zig");
const fa = zsrc.fa;
const CF = zsrc.CF;
const Entry = zsrc.Entry;
const ZipErro = zsrc.ZipErro;
const fit32 = zsrc.fit32;
const put16 = zsrc.put16;
const put32 = zsrc.put32;
const write = zsrc.write;
const rd16 = zsrc.rd16;
const rd32 = zsrc.rd32;
const read = zsrc.read;
test "write then read gives the same entries; the same input gives the same bytes" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const es = [_]Entry{ .{ .name = "site/a.md", .data = "hello" }, .{ .name = "deploy/index.html", .data = "<p>x</p>" } };
const z1 = try write(a, &es);
const z2 = try write(a, &es);
try std.testing.expectEqualSlices(u8, z1, z2);
const back = try read(a, z1, 1 << 20);
try std.testing.expectEqual(@as(usize, 2), back.len);
try std.testing.expectEqualStrings("deploy/index.html", back[1].name);
try std.testing.expectEqualStrings("<p>x</p>", back[1].data);
}
test "unsafe names, duplicates, oversize and damage are refused" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
try std.testing.expectError(ZipErro.BadEntry, read(a, try write(a, &.{.{ .name = "../evil", .data = "x" }}), 100));
try std.testing.expectError(ZipErro.Duplicate, read(a, try write(a, &.{ .{ .name = "A.md", .data = "x" }, .{ .name = "a.md", .data = "y" } }), 100));
try std.testing.expectError(ZipErro.EntryTooBig, read(a, try write(a, &.{.{ .name = "big", .data = "0123456789" }}), 5));
const z = try write(a, &.{.{ .name = "f", .data = "abc" }});
z[31] ^= 0xff;
try std.testing.expectError(ZipErro.BadCrc, read(a, z, 100));
try std.testing.expectError(ZipErro.NotZip, read(a, "not a zip file at all, no", 100));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
