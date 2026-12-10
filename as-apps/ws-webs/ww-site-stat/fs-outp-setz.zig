// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Hold every file a build makes until the end
// Flo: add(rel, bytes) / addCopy(rel, path) > duplicate rel ? error naming both : append > sorted() for the writer, limit guard and manifest
// I/O: arena, deploy-relative path ('/' separators), bytes or source path, step, class > OutSet with files[] (sorted on request)
// ===================================================================
pub const std = @import("std");
pub const fa = @import("fs-file-atom.zig");
pub const Class = enum { html, asset, media, data, host };
pub const OutFile = struct {
rel: []const u8,
data: ?[]const u8 = null,
src: []const u8 = "",
size: u64 = 0,
step: []const u8,
class: Class,
from: []const u8 = "",
};
pub const OutSet = struct {
a: std.mem.Allocator,
files: std.ArrayListUnmanaged(OutFile) = .empty,
index: std.StringHashMapUnmanaged(usize) = .empty,
lower: std.StringHashMapUnmanaged(usize) = .empty,
clash: []const u8 = "",
pub fn caseKey(a: std.mem.Allocator, rel: []const u8, host: bool) ![]u8 {
const k = try std.mem.concat(a, u8, &.{ if (host) "@" else "", rel });
_ = std.ascii.lowerString(k, k);
return k;
}
fn put(o: *OutSet, f: OutFile) !void {
if (!fa.relSafe(f.rel)) {
o.clash = try std.mem.concat(o.a, u8, &.{ "unsafe output path: ", f.rel });
return error.OutputClash;
}
const gop = try o.index.getOrPut(o.a, f.rel);
if (gop.found_existing) {
const old = o.files.items[gop.value_ptr.*];
o.clash = try std.mem.concat(o.a, u8, &.{ f.rel, " comes from both ", old.from, " and ", f.from });
return error.OutputClash;
}
const low = try caseKey(o.a, f.rel, f.class == .host);
const lop = try o.lower.getOrPut(o.a, low);
if (lop.found_existing) {
const old = o.files.items[lop.value_ptr.*];
o.clash = try std.mem.concat(o.a, u8, &.{ f.rel, " and ", old.rel, " differ only by upper/lower case (one file on Windows and macOS): rename one" });
return error.OutputClash;
}
lop.value_ptr.* = o.files.items.len;
gop.value_ptr.* = o.files.items.len;
try o.files.append(o.a, f);
}
pub fn add(o: *OutSet, rel: []const u8, data: []const u8, step: []const u8, class: Class, from: []const u8) !void {
try o.put(.{ .rel = rel, .data = data, .size = data.len, .step = step, .class = class, .from = from });
}
pub fn addCopy(o: *OutSet, rel: []const u8, src: []const u8, size: u64, step: []const u8, class: Class, from: []const u8) !void {
try o.put(.{ .rel = rel, .src = src, .size = size, .step = step, .class = class, .from = from });
}
pub fn has(o: *const OutSet, rel: []const u8) bool {
return o.index.contains(rel);
}
pub fn get(o: *OutSet, rel: []const u8) ?*OutFile {
const i = o.index.get(rel) orelse return null;
return &o.files.items[i];
}
pub fn setData(o: *OutSet, rel: []const u8, data: []const u8) void {
if (o.get(rel)) |f| {
f.data = data;
f.size = data.len;
}
}
pub fn sorted(o: *OutSet) []OutFile {
std.mem.sort(OutFile, o.files.items, {}, struct {
fn lt(_: void, x: OutFile, y: OutFile) bool {
return std.mem.lessThan(u8, x.rel, y.rel);
}
}.lt);
o.index.clearRetainingCapacity();
for (o.files.items, 0..) |f, i| o.index.put(o.a, f.rel, i) catch {};
o.lower.clearRetainingCapacity();
for (o.files.items, 0..) |f, i| o.lower.put(o.a, caseKey(o.a, f.rel, f.class == .host) catch continue, i) catch {};
return o.files.items;
}
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
