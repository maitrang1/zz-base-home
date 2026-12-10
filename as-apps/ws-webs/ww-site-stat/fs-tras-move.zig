// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Move old output files to the trash, never delete
// Flo: paths > trash.exe set and found ? `exe trash [--repo R] p1 p2 ...` in chunks : rename each into <trash dir>/<site>/<stamp>/<rel> (clash: _2, _3) ; cross-drive = copy then remove original
// I/O: io, arena, module Config, account root, label (site id), base folder, relative paths, now > Moved{ moved, failed, where }
// ===================================================================
pub const std = @import("std");
pub const cl = @import("cf-conf-load.zig");
pub const fa = @import("fs-file-atom.zig");
pub const er = @import("pc-exec-runz.zig");
pub const clk = @import("ti-cloc-util.zig");
pub const CF = .{ .chunk = @as(usize, 100), .timeout_s = @as(u32, 300), .dir = ".trash" };
pub const Moved = struct { moved: usize = 0, failed: usize = 0, where: []const u8 = "" };
pub fn trashRoot(a: std.mem.Allocator, cfg: cl.Config, root: []const u8) ![]const u8 {
if (cfg.trash.dir.len > 0) return cfg.trash.dir;
return std.fs.path.join(a, &.{ root, CF.dir });
}
pub fn moveOne(io: std.Io, a: std.mem.Allocator, src: []const u8, dest_in: []const u8) !void {
var dest = dest_in;
var k: u32 = 2;
while (fa.exists(io, dest)) : (k += 1) {
const ext = std.fs.path.extension(dest_in);
dest = try std.fmt.allocPrint(a, "{s}_{d}{s}", .{ dest_in[0 .. dest_in.len - ext.len], k, ext });
if (k > 999) return error.PathAlreadyExists;
}
if (std.fs.path.dirname(dest)) |d| try fa.mkdirs(io, d);
std.Io.Dir.rename(std.Io.Dir.cwd(), src, std.Io.Dir.cwd(), dest, io) catch |e| {
if (e != error.CrossDevice or fa.isDir(io, src)) return e;
try fa.copy(io, a, src, dest);
try std.Io.Dir.cwd().deleteFile(io, src);
};
}
pub fn batch(io: std.Io, a: std.mem.Allocator, cfg: cl.Config, root: []const u8, label: []const u8, base: []const u8, rels: []const []const u8, now_s: i64) Moved {
var m = Moved{};
if (rels.len == 0) return m;
if (cfg.trash.exe.len > 0 and fa.exists(io, cfg.trash.exe)) {
m.where = cfg.trash.exe;
var i: usize = 0;
while (i < rels.len) : (i += CF.chunk) {
const part = rels[i..@min(rels.len, i + CF.chunk)];
var argv: std.ArrayListUnmanaged([]const u8) = .empty;
argv.append(a, cfg.trash.exe) catch return m;
argv.append(a, "trash") catch return m;
if (cfg.trash.repo.len > 0) {
argv.append(a, "--repo") catch return m;
argv.append(a, cfg.trash.repo) catch return m;
}
for (part) |r| argv.append(a, fa.under(a, base, r) catch return m) catch return m;
const res = er.run(io, a, argv.items, CF.timeout_s, null, "");
for (part) |r| {
const p = fa.under(a, base, r) catch continue;
if (res.started and res.code == 0 and !fa.exists(io, p)) m.moved += 1 else m.failed += 1;
}
}
return m;
}
var sb: [13]u8 = undefined;
const stamp = clk.fileStamp(&sb, now_s);
const troot = trashRoot(a, cfg, root) catch return m;
m.where = std.fs.path.join(a, &.{ troot, label, stamp }) catch return m;
for (rels) |r| {
const src = fa.under(a, base, r) catch {
m.failed += 1;
continue;
};
if (!fa.exists(io, src)) continue;
const dst = fa.under(a, m.where, r) catch {
m.failed += 1;
continue;
};
moveOne(io, a, src, dst) catch {
m.failed += 1;
continue;
};
m.moved += 1;
}
return m;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
