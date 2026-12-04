// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Atomic writes, safe paths and capped file reads
// Flo: write: mkdir parent > <path>.part > rename over <path> ; list: walk > keep files > '/' separators > sort
// I/O: io, allocator, paths, bytes > files on disk / slices / sorted path lists
// ===================================================================
pub const std = @import("std");
pub const CF = .{ .part = ".part", .copy_buf = @as(usize, 1 << 16) };
pub const cwd = std.Io.Dir.cwd;
pub fn exists(io: std.Io, p: []const u8) bool {
cwd().access(io, p, .{}) catch return false;
return true;
}
pub fn isDir(io: std.Io, p: []const u8) bool {
const st = cwd().statFile(io, p, .{}) catch return false;
return st.kind == .directory;
}
pub fn mkdirs(io: std.Io, p: []const u8) !void {
if (p.len == 0) return;
try cwd().createDirPath(io, p);
}
pub fn read(io: std.Io, a: std.mem.Allocator, p: []const u8, max_bytes: usize) ![]u8 {
return cwd().readFileAlloc(io, p, a, .limited(max_bytes));
}
pub fn readOpt(io: std.Io, a: std.mem.Allocator, p: []const u8, max_bytes: usize) !?[]u8 {
return read(io, a, p, max_bytes) catch |e| switch (e) {
error.FileNotFound, error.NotDir => null,
else => e,
};
}
pub fn writeAtomic(io: std.Io, a: std.mem.Allocator, p: []const u8, data: []const u8) !void {
if (std.fs.path.dirname(p)) |d| try mkdirs(io, d);
const tmp = try std.mem.concat(a, u8, &.{ p, CF.part });
defer a.free(tmp);
try cwd().writeFile(io, .{ .sub_path = tmp, .data = data });
try std.Io.Dir.rename(cwd(), tmp, cwd(), p, io);
}
pub fn writeIfChanged(io: std.Io, a: std.mem.Allocator, p: []const u8, data: []const u8) !bool {
const old = readOpt(io, a, p, data.len + 2) catch |e| switch (e) {
error.StreamTooLong => null,
else => return e,
};
if (old) |o| {
defer a.free(o);
if (std.mem.eql(u8, o, data)) return false;
}
try writeAtomic(io, a, p, data);
return true;
}
pub fn copy(io: std.Io, a: std.mem.Allocator, src: []const u8, dst: []const u8) !void {
if (std.fs.path.dirname(dst)) |d| try mkdirs(io, d);
const tmp = try std.mem.concat(a, u8, &.{ dst, CF.part });
defer a.free(tmp);
{
const s = try cwd().openFile(io, src, .{});
defer s.close(io);
const d = try cwd().createFile(io, tmp, .{});
defer d.close(io);
const buf = try a.alloc(u8, CF.copy_buf);
defer a.free(buf);
while (true) {
const n = s.readStreaming(io, &.{buf}) catch |e| switch (e) {
error.EndOfStream => break,
else => return e,
};
if (n == 0) break;
try d.writeStreamingAll(io, buf[0..n]);
}
}
try std.Io.Dir.rename(cwd(), tmp, cwd(), dst, io);
}
pub fn size(io: std.Io, p: []const u8) ?u64 {
const st = cwd().statFile(io, p, .{}) catch return null;
return st.size;
}
pub fn relSafe(rel: []const u8) bool {
if (rel.len == 0 or rel.len > 1024) return false;
if (rel[0] == '/' or rel[0] == '\\') return false;
if (std.mem.indexOfAny(u8, rel, "\\:*?\"<>|\x00") != null) return false;
var it = std.mem.splitScalar(u8, rel, '/');
while (it.next()) |part| {
if (part.len == 0) return false;
if (std.mem.trimEnd(u8, part, ". ").len == 0) return false;
if (part[part.len - 1] == '.' or part[part.len - 1] == ' ') return false;
for (part) |ch| if (ch < 0x20) return false;
if (isDevice(part)) return false;
}
return true;
}
pub fn isDevice(part: []const u8) bool {
const stem = part[0 .. std.mem.indexOfScalar(u8, part, '.') orelse part.len];
const DEV = [_][]const u8{ "con", "prn", "aux", "nul", "conin$", "conout$" };
for (DEV) |d| if (std.ascii.eqlIgnoreCase(stem, d)) return true;
if (stem.len == 4 and (std.ascii.startsWithIgnoreCase(stem, "com") or std.ascii.startsWithIgnoreCase(stem, "lpt")) and stem[3] >= '0' and stem[3] <= '9') return true;
return false;
}
pub fn under(a: std.mem.Allocator, root: []const u8, rel: []const u8) ![]u8 {
const native = try a.dupe(u8, rel);
defer a.free(native);
std.mem.replaceScalar(u8, native, '/', std.fs.path.sep);
return std.fs.path.join(a, &.{ root, native });
}
pub const Item = struct { rel: []const u8, size: u64 };
pub fn itemLess(_: void, x: Item, y: Item) bool {
return std.mem.lessThan(u8, x.rel, y.rel);
}
pub fn list(io: std.Io, a: std.mem.Allocator, root: []const u8, skip: []const []const u8) ![]Item {
var out: std.ArrayListUnmanaged(Item) = .empty;
var dir = cwd().openDir(io, root, .{ .iterate = true }) catch |e| switch (e) {
error.FileNotFound, error.NotDir => return out.toOwnedSlice(a),
else => return e,
};
defer dir.close(io);
var w = try dir.walkSelectively(a);
defer w.deinit();
while (try w.next(io)) |e| {
var skipped = false;
for (skip) |s| if (std.mem.eql(u8, s, e.basename)) {
skipped = true;
};
if (skipped) continue;
switch (e.kind) {
.directory => try w.enter(io, e),
.file => {
const rel = try a.dupe(u8, e.path);
std.mem.replaceScalar(u8, rel, '\\', '/');
const st = e.dir.statFile(io, e.basename, .{}) catch continue;
try out.append(a, .{ .rel = rel, .size = st.size });
},
else => {},
}
}
std.mem.sort(Item, out.items, {}, itemLess);
return out.toOwnedSlice(a);
}
pub fn emptyDirs(io: std.Io, a: std.mem.Allocator, root: []const u8, skip: []const []const u8) ![]const []const u8 {
var dirs: std.ArrayListUnmanaged([]const u8) = .empty;
var full: std.StringHashMapUnmanaged(void) = .empty;
var dir = cwd().openDir(io, root, .{ .iterate = true }) catch |e| switch (e) {
error.FileNotFound, error.NotDir => return dirs.toOwnedSlice(a),
else => return e,
};
defer dir.close(io);
var w = try dir.walkSelectively(a);
defer w.deinit();
while (try w.next(io)) |e| {
var skipped = false;
for (skip) |s| if (std.mem.eql(u8, s, e.basename)) {
skipped = true;
};
if (skipped) continue;
const rel = try a.dupe(u8, e.path);
std.mem.replaceScalar(u8, rel, '\\', '/');
if (e.kind == .directory) {
try dirs.append(a, rel);
try w.enter(io, e);
continue;
}
var cut = rel.len;
while (std.mem.lastIndexOfScalar(u8, rel[0..cut], '/')) |i| : (cut = i) try full.put(a, rel[0..i], {});
}
std.mem.sort([]const u8, dirs.items, {}, struct {
fn lt(_: void, x: []const u8, y: []const u8) bool {
return std.mem.lessThan(u8, x, y);
}
}.lt);
var out: std.ArrayListUnmanaged([]const u8) = .empty;
for (dirs.items) |d| {
if (full.contains(d)) continue;
if (out.items.len > 0) {
const last = out.items[out.items.len - 1];
if (d.len > last.len and d[last.len] == '/' and std.mem.startsWith(u8, d, last)) continue;
}
try out.append(a, d);
}
return out.toOwnedSlice(a);
}
pub fn sha256Hex(data: []const u8) [64]u8 {
var h: [32]u8 = undefined;
std.crypto.hash.sha2.Sha256.hash(data, &h, .{});
return std.fmt.bytesToHex(h, .lower);
}
pub fn sha256File(io: std.Io, path: []const u8, max: u64) ![64]u8 {
const f = try cwd().openFile(io, path, .{});
defer f.close(io);
var st = std.crypto.hash.sha2.Sha256.init(.{});
var buf: [64 << 10]u8 = undefined;
var total: u64 = 0;
while (true) {
const n = f.readStreaming(io, &.{&buf}) catch |e| switch (e) {
error.EndOfStream => break,
else => return e,
};
if (n == 0) break;
total += n;
if (total > max) return error.FileTooBig;
st.update(buf[0..n]);
}
var h: [32]u8 = undefined;
st.final(&h);
return std.fmt.bytesToHex(h, .lower);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
