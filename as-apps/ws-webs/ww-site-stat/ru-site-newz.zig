// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Create a site from a starter or a copy
// Flo: check id + folder free > plan files > (dry-run ? return plan) > copy starter or source > write 00-config-site.json (domain, project reset) > registry row enabled:false > account .gitignore
// I/O: io, arena, kit_dir, account root, new domain, starter or source site, no_posts, dry > Result{ files written, plan } or an error with a reason
// ===================================================================
pub const std = @import("std");
pub const fa = @import("fs-file-atom.zig");
pub const sr = @import("st-site-regi.zig");
pub const sc = @import("cf-site-conf.zig");
pub const jl = @import("pa-json-load.zig");
pub const kd = @import("st-kitz-data.zig");
pub const CF = .{ .dirs = [_][]const u8{ "source/posts", "source/pages", "source/media" }, .project_max = @as(usize, 58), .max = @as(usize, 64 << 20) };
pub const GITIGNORE = ".secrets/\n.cache/\n.trash/\nsites/*/deploy/\nsites/*/deploy-stage/\n";
pub const Opts = struct { domain: []const u8, starter: []const u8 = "blank", from: []const u8 = "", no_posts: bool = false, dry: bool = false };
pub const Result = struct { files: usize = 0, plan: []const []const u8 = &.{}, why: []const u8 = "" };
pub const NewErro = error{ BadDomain, Exists, NoSource, BadStarter, BadSource };
pub fn projectOf(a: std.mem.Allocator, domain: []const u8) ![]const u8 {
const p = try a.dupe(u8, domain[0..@min(domain.len, CF.project_max)]);
std.mem.replaceScalar(u8, p, '.', '-');
return std.mem.trim(u8, p, "-");
}
pub const KEEP = [_][]const u8{ "Home", "Blog", "Page", "Post", "Tags", "Search", "Contact", "About", "Privacy", "Terms", "Review", "Email" };
pub fn baseConfig(a: std.mem.Allocator, domain: []const u8) !sc.Site {
var s = sc.Site{};
s.domain.primary = domain;
s.domain.brand = domain;
s.host.project = try projectOf(a, domain);
s.translate.keep = &KEEP;
return s;
}
pub fn create(io: std.Io, a: std.mem.Allocator, kit_dir: []const u8, root: []const u8, o: Opts, res: *Result) !void {
if (!sc.hostOk(o.domain)) return NewErro.BadDomain;
var d = jl.Diag{};
const rows = try sr.load(io, a, root, &d);
const dir = try sr.siteDir(a, root, o.domain);
if (sr.find(rows, o.domain) != null or fa.exists(io, dir)) return NewErro.Exists;
var plan: std.ArrayListUnmanaged([]const u8) = .empty;
const W = struct { rel: []const u8, data: []const u8 };
var files: std.ArrayListUnmanaged(W) = .empty;
var site: sc.Site = undefined;
if (o.from.len > 0) {
if (sr.find(rows, o.from) == null) return NewErro.NoSource;
site = sr.loadSite(io, a, root, o.from, &d) catch return NewErro.BadSource;
if (site.isStub()) return NewErro.BadSource;
const src_dir = try sr.sitePath(a, root, o.from, "source");
for (try fa.list(io, a, src_dir, &.{})) |it| {
if (o.no_posts and std.mem.startsWith(u8, it.rel, "posts/")) continue;
try files.append(a, .{ .rel = try std.mem.concat(a, u8, &.{ "source/", it.rel }), .data = try fa.read(io, a, try fa.under(a, src_dir, it.rel), CF.max) });
}
site.domain.primary = o.domain;
site.domain.aliases = &.{};
site.domain.canonical = "";
if (std.mem.eql(u8, site.domain.brand, o.from)) site.domain.brand = o.domain;
site.host.project = try projectOf(a, o.domain);
site.stage = .{};
} else {
if (!kd.isStarter(o.starter)) return NewErro.BadStarter;
const prefix = try std.mem.concat(a, u8, &.{ "starters/", o.starter, "/" });
for (try kd.list(io, a, kit_dir, prefix)) |f| try files.append(a, .{ .rel = f.rel, .data = f.data });
site = try baseConfig(a, o.domain);
}
try files.append(a, .{ .rel = "00-config-site.json", .data = try sc.render(a, site) });
for (files.items) |f| {
if (!fa.relSafe(f.rel)) return NewErro.BadSource;
try plan.append(a, try std.mem.concat(a, u8, &.{ "write sites/", o.domain, "/", f.rel }));
}
try plan.append(a, try std.mem.concat(a, u8, &.{ "add ", o.domain, " to 00-config-sites.json (off)" }));
res.plan = try plan.toOwnedSlice(a);
res.files = files.items.len;
if (o.dry) return;
_ = try sc.parse(a, files.items[files.items.len - 1].data, &d);
for (CF.dirs) |sub| try fa.mkdirs(io, try fa.under(a, dir, sub));
for (files.items) |f| try fa.writeAtomic(io, a, try fa.under(a, dir, f.rel), f.data);
var next: std.ArrayListUnmanaged(sr.Row) = .empty;
try next.appendSlice(a, rows);
try next.append(a, .{ .id = o.domain, .enabled = false });
try sr.save(io, a, root, next.items);
const gi = try std.fs.path.join(a, &.{ root, ".gitignore" });
if (!fa.exists(io, gi)) try fa.writeAtomic(io, a, gi, GITIGNORE);
}
pub fn setEnabled(io: std.Io, a: std.mem.Allocator, root: []const u8, id: []const u8, on: bool) !bool {
var d = jl.Diag{};
const rows = try sr.load(io, a, root, &d);
const i = sr.find(rows, id) orelse return error.NoSite;
if (rows[i].enabled == on) return false;
const copy = try a.dupe(sr.Row, rows);
copy[i].enabled = on;
try sr.save(io, a, root, copy);
return true;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
