// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Find an app's partner data folders and the database files named after it
// Flo: part_loca_list `top=glob` > repo path under `top` > expand each `*` over real folders > keep those that hold the rest of the path | db files: <folder>/ or <folder>/data/, <name>.db or <name>-<4 letters>.db (+ -wal -shm -journal)
// I/O: Ctxz + root + repo path > existing partner folders; folder + old name > file paths inside it; list > anchor folder names
// ===================================================================
const std = @import("std");
const cx = @import("ct-ctrl-ctxz.zig");
pub const CF = .{ .dirz = [_][]const u8{ "", "data/" }, .exte = ".db", .side = [_][]const u8{ "", "-wal", "-shm", "-journal" }, .hold = [_][]const u8{ "<nich>", "<niche>", "<id>" }, .tmpl = "-{s}" };
pub const Part = struct { top: []const u8, glob: []const u8 };
pub fn partOf(item: []const u8) ?Part {
const eqlx = std.mem.indexOfScalar(u8, item, '=') orelse return null;
const top = std.mem.trim(u8, item[0..eqlx], "/");
const glob = std.mem.trim(u8, item[eqlx + 1 ..], "/");
return if (top.len == 0 or glob.len == 0) null else .{ .top = top, .glob = glob };
}
fn kids(ctxz: *const cx.Ctxz, dirz: []const u8, want: std.Io.File.Kind) ![]const []const u8 {
var list: std.ArrayList([]const u8) = .empty;
var dirh = std.Io.Dir.cwd().openDir(ctxz.iozz, try ctxz.nati(dirz), .{ .iterate = true }) catch return &.{};
defer dirh.close(ctxz.iozz);
var iter = dirh.iterate();
while (try iter.next(ctxz.iozz)) |entr| { if (entr.kind == want) try list.append(ctxz.allo, try ctxz.allo.dupe(u8, entr.name)); }
return list.toOwnedSlice(ctxz.allo);
}
pub fn partDirs(ctxz: *const cx.Ctxz, root: []const u8, rela: []const u8) ![]const Part {
var outz: std.ArrayList(Part) = .empty;
for (ctxz.conf.part_loca_list) |item| {
const part = partOf(item) orelse continue;
if (rela.len <= part.top.len + 1 or !std.mem.startsWith(u8, rela, part.top) or rela[part.top.len] != '/') continue;
const rest = rela[part.top.len + 1 ..];
var curr: std.ArrayList([]const u8) = .empty;
try curr.append(ctxz.allo, std.mem.trimEnd(u8, root, "/"));
var iter = std.mem.splitScalar(u8, part.glob, '/');
while (iter.next()) |segm| {
var next: std.ArrayList([]const u8) = .empty;
for (curr.items) |dirz| {
if (!std.mem.eql(u8, segm, "*")) { try next.append(ctxz.allo, try std.fmt.allocPrint(ctxz.allo, "{s}/{s}", .{ dirz, segm })); continue; }
for (try kids(ctxz, dirz, .directory)) |name| try next.append(ctxz.allo, try std.fmt.allocPrint(ctxz.allo, "{s}/{s}", .{ dirz, name }));
}
curr = next;
}
for (curr.items) |dirz| { if (ctxz.exists(try std.fmt.allocPrint(ctxz.allo, "{s}/{s}", .{ dirz, rest }))) try outz.append(ctxz.allo, .{ .top = dirz, .glob = rest }); }
}
return outz.toOwnedSlice(ctxz.allo);
}
fn dbTail(rest: []const u8) bool {
const nich: usize = if (rest.len > 5 and rest[0] == '-') 5 else 0;
for (rest[@min(1, nich)..nich]) |byte| { if (!std.ascii.isLower(byte)) return false; }
if (!std.mem.startsWith(u8, rest[nich..], CF.exte)) return false;
for (CF.side) |side| { if (std.mem.eql(u8, rest[nich + CF.exte.len ..], side)) return true; }
return false;
}
pub fn dbList(ctxz: *const cx.Ctxz, dirz: []const u8, name: []const u8) ![]const []const u8 {
var outz: std.ArrayList([]const u8) = .empty;
for (CF.dirz) |sub| {
for (try kids(ctxz, try std.fmt.allocPrint(ctxz.allo, "{s}/{s}", .{ dirz, sub }), .file)) |file| { if (std.mem.startsWith(u8, file, name) and dbTail(file[name.len..])) try outz.append(ctxz.allo, try std.fmt.allocPrint(ctxz.allo, "{s}{s}", .{ sub, file })); }
}
return outz.toOwnedSlice(ctxz.allo);
}
pub fn anchList(ctxz: *const cx.Ctxz) ![]const []const u8 {
var outz: std.ArrayList([]const u8) = .empty;
for (ctxz.conf.part_loca_list) |item| {
const part = partOf(item) orelse continue;
const last = std.fs.path.basenamePosix(part.glob);
if (!std.mem.eql(u8, last, "*")) try outz.append(ctxz.allo, last);
}
return outz.toOwnedSlice(ctxz.allo);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
