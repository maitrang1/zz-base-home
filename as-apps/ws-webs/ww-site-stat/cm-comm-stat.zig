// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The read-only status command: config, sites, counts
// Flo: ctx (root optional) > registry > per site: config, counts, .build-ok, deploy file count vs host limit, keep_until days > text or one JSON document
// I/O: --config --account-root --json > stdout report, exit 0 when it ran (also when nothing is set up yet), 2 for a bad call or config
// ===================================================================
const std = @import("std");
const ctxm = @import("ct-ctrl-ctxz.zig");
const out = @import("io-outp-text.zig");
const sr = @import("st-site-regi.zig");
const sc = @import("cf-site-conf.zig");
const cl = @import("cf-conf-load.zig");
const jl = @import("pa-json-load.zig");
const fa = @import("fs-file-atom.zig");
const build_options = @import("build_options");
const CF = .{ .ok_marker = ".build-ok" };
pub const Row = struct {
id: []const u8,
enabled: bool,
kind: []const u8 = "",
target: []const u8 = "",
posts: usize = 0,
pages: usize = 0,
deploy_files: usize = 0,
built: bool = false,
limit_files: u32 = 0,
limit_pct: u32 = 0,
keep_until: []const u8 = "",
days_left: i64 = 0,
problem: []const u8 = "",
};
pub fn countItems(io: std.Io, a: std.mem.Allocator, dir: []const u8, index: []const u8) usize {
const items = fa.list(io, a, dir, &.{}) catch return 0;
var n: usize = 0;
for (items) |it| {
const base = std.fs.path.basename(it.rel);
if (std.mem.eql(u8, base, index) and std.mem.count(u8, it.rel, "/") == 1) n += 1;
}
return n;
}
pub fn rowFor(c: ctxm.Ctx, r: sr.Row) Row {
const a = c.a;
var row = Row{ .id = r.id, .enabled = r.enabled };
var d = jl.Diag{};
const s = sr.loadSite(c.io, a, c.root, r.id, &d) catch |e| {
var b: [512]u8 = undefined;
row.problem = if (e == error.FileNotFound) "site config missing" else (a.dupe(u8, d.text(&b)) catch "bad site config");
return row;
};
row.kind = s.kind;
row.target = s.host.target;
const src = sr.sitePath(a, c.root, r.id, "source") catch return row;
row.posts = countItems(c.io, a, std.fs.path.join(a, &.{ src, "posts" }) catch return row, "index.md");
row.pages = countItems(c.io, a, std.fs.path.join(a, &.{ src, "pages" }) catch return row, "index.html");
const dep = sr.sitePath(a, c.root, r.id, "deploy") catch return row;
const none: []fa.Item = &.{};
row.deploy_files = (fa.list(c.io, a, dep, &.{}) catch none).len;
row.built = fa.exists(c.io, sr.sitePath(a, c.root, r.id, CF.ok_marker) catch return row);
row.limit_files = cl.hostLimit(c.cfg.limits, s.host.target).files;
if (row.limit_files > 0) row.limit_pct = @intCast(@min(row.deploy_files * 100 / row.limit_files, 999));
if (s.isStub()) {
row.keep_until = s.keep_until;
if (@import("ti-cloc-util.zig").parse(s.keep_until)) |t| row.days_left = @divFloor(t - c.nowS(), 86400);
}
return row;
}
pub fn run(init: std.process.Init, rest: []const []const u8) u8 {
var code: u8 = 0;
const c = ctxm.open(init, rest, .none, &code) orelse return code;
const a = c.a;
var rows: std.ArrayListUnmanaged(Row) = .empty;
var root_ok = false;
var problem: []const u8 = "";
if (c.root.len > 0) {
root_ok = fa.isDir(c.io, c.root);
var d = jl.Diag{};
if (root_ok) {
const reg = sr.load(c.io, a, c.root, &d) catch blk: {
var b: [512]u8 = undefined;
problem = a.dupe(u8, d.text(&b)) catch "bad site list";
break :blk &[_]sr.Row{};
};
for (reg) |r| rows.append(a, rowFor(c, r)) catch return 1;
}
}
var on: usize = 0;
for (rows.items) |r| {
if (r.enabled) on += 1;
}
if (c.json) {
out.json(c.io, .{ .ok = true, .schema = 1, .app = "ww-site-stat", .cmd = "status", .exit = 0, .run_id = out.run_id, .version = build_options.version, .config = c.cfg_path, .account_root = c.root, .root_ok = root_ok, .registry_problem = problem, .limits_as_of = c.cfg.limits.as_of, .sites = rows.items });
return 0;
}
out.say(c.io, "ww-site-stat {s}", .{build_options.version});
out.say(c.io, "config: {s}", .{c.cfg_path});
if (c.root.len == 0) {
out.say(c.io, "account root: not set (pass --account-root or set account_root)", .{});
} else {
out.say(c.io, "account root: {s}{s}", .{ c.root, if (root_ok) "" else " (missing)" });
}
if (problem.len > 0) out.say(c.io, "site list problem: {s}", .{problem});
for (rows.items) |r| {
if (r.problem.len > 0) {
out.say(c.io, "  {s}  {s}  problem: {s}", .{ r.id, if (r.enabled) "on " else "off", r.problem });
continue;
}
if (std.mem.eql(u8, r.kind, "redirect")) {
out.say(c.io, "  {s}  {s}  redirect stub  keep until {s} ({d} days left){s}", .{ r.id, if (r.enabled) "on " else "off", r.keep_until, r.days_left, if (r.days_left < 30) "  EXPIRES SOON" else "" });
continue;
}
out.say(c.io, "  {s}  {s}  {s}  posts {d}  pages {d}  deploy {d} files  built {s}  limit {d}/{d} ({d}%)", .{ r.id, if (r.enabled) "on " else "off", r.target, r.posts, r.pages, r.deploy_files, if (r.built) "yes" else "no", r.deploy_files, r.limit_files, r.limit_pct });
}
out.say(c.io, "ok: {d} sites ({d} on, {d} off), limits as of {s}", .{ rows.items.len, on, rows.items.len - on, c.cfg.limits.as_of });
return 0;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
