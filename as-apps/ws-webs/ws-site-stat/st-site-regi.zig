// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The account site list and folder paths
// Flo: load: missing file = empty list > strict parse > ids valid and unique ; save: sort by id > atomic write ; paths: <root>/sites/<id>/...
// I/O: io, arena, account root, rows > []Row / file on disk / path strings
// ===================================================================
pub const std = @import("std");
pub const jl = @import("pa-json-load.zig");
pub const fa = @import("fs-file-atom.zig");
pub const sc = @import("cf-site-conf.zig");
pub const CF = .{ .file = "00-config-sites.json", .sites = "sites", .site_cfg = "00-config-site.json", .urls = "00-urls.json", .max = @as(usize, 4 << 20) };
pub const Row = struct { id: []const u8, enabled: bool = false };
pub fn regPath(a: std.mem.Allocator, root: []const u8) ![]u8 {
return std.fs.path.join(a, &.{ root, CF.file });
}
pub fn siteDir(a: std.mem.Allocator, root: []const u8, id: []const u8) ![]u8 {
if (!sc.hostOk(id)) return error.BadSiteId;
return std.fs.path.join(a, &.{ root, CF.sites, id });
}
pub fn sitePath(a: std.mem.Allocator, root: []const u8, id: []const u8, rel: []const u8) ![]u8 {
return fa.under(a, try siteDir(a, root, id), rel);
}
pub fn cfgPath(a: std.mem.Allocator, root: []const u8, id: []const u8) ![]u8 {
return sitePath(a, root, id, CF.site_cfg);
}
pub fn urlsPath(a: std.mem.Allocator, root: []const u8, id: []const u8) ![]u8 {
return sitePath(a, root, id, CF.urls);
}
pub fn load(io: std.Io, a: std.mem.Allocator, root: []const u8, d: *jl.Diag) ![]Row {
const text = (try fa.readOpt(io, a, try regPath(a, root), CF.max)) orelse return &.{};
const rows = try jl.parse([]Row, a, text, d);
for (rows, 0..) |r, i| {
if (!sc.hostOk(r.id)) {
d.key = "id";
d.why = "a site id must be its lowercase domain in key";
return error.ConfigValue;
}
for (rows[0..i]) |q| if (std.mem.eql(u8, q.id, r.id)) {
d.key = "id";
d.why = "a site is listed twice in key";
return error.ConfigValue;
};
}
return rows;
}
pub fn rowLess(_: void, x: Row, y: Row) bool {
return std.mem.lessThan(u8, x.id, y.id);
}
pub fn save(io: std.Io, a: std.mem.Allocator, root: []const u8, rows: []const Row) !void {
const sorted = try a.dupe(Row, rows);
std.mem.sort(Row, sorted, {}, rowLess);
const body = try std.json.Stringify.valueAlloc(a, sorted, .{ .whitespace = .indent_2 });
try fa.writeAtomic(io, a, try regPath(a, root), try std.mem.concat(a, u8, &.{ body, "\n" }));
}
pub fn find(rows: []const Row, id: []const u8) ?usize {
for (rows, 0..) |r, i| if (std.mem.eql(u8, r.id, id)) return i;
return null;
}
pub fn loadSite(io: std.Io, a: std.mem.Allocator, root: []const u8, id: []const u8, d: *jl.Diag) !sc.Site {
const text = try fa.read(io, a, try cfgPath(a, root, id), CF.max);
return sc.parse(a, text, d);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
