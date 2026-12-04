// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Export a site as one zip, or import one
// Flo: export: build into .cache/<site>/export (--target) > entries sorted > old zip to trash > atomic write ; import: read + check every entry > site/ entries > sites/<id>/ > registry row off
// I/O: export <site> [--target x] [--out file.zip] · import <file.zip> [--to new.domain] [--dry-run] > the zip / a new site folder; exit 0 | 2 usage | 1 failed
// ===================================================================
const std = @import("std");
const ctxm = @import("ct-ctrl-ctxz.zig");
const out = @import("io-outp-text.zig");
const cl = @import("cf-conf-load.zig");
const sc = @import("cf-site-conf.zig");
const sr = @import("st-site-regi.zig");
const jl = @import("pa-json-load.zig");
const fa = @import("fs-file-atom.zig");
const zp = @import("ec-zipp-pack.zig");
const br = @import("bu-buil-runz.zig");
const md = @import("bu-migr-docz.zig");
const tm = @import("fs-tras-move.zig");
const dm = @import("ru-doma-move.zig");
const sn = @import("ru-site-newz.zig");
const CF = .{ .max = @as(usize, 64 << 20), .exports = "exports" };
fn addTree(a: std.mem.Allocator, io: std.Io, list: *std.ArrayListUnmanaged(zp.Entry), dir: []const u8, prefix: []const u8, max: usize) !void {
for (try fa.list(io, a, dir, &.{})) |it| {
try list.append(a, .{ .name = try std.mem.concat(a, u8, &.{ prefix, it.rel }), .data = try fa.read(io, a, try fa.under(a, dir, it.rel), max) });
}
}
pub fn exportCmd(init: std.process.Init, rest: []const []const u8) u8 {
var code: u8 = 0;
const c = ctxm.open(init, rest, .root, &code) orelse return code;
const a = c.a;
const id = c.args.at(0) orelse c.args.get("site") orelse return out.fail(c.io, 2, "usage", "export needs a site: ws-site-stat export <site> [--target x]", .{});
if (!sc.hostOk(id)) return out.fail(c.io, 2, "usage", "'{s}' is not a site id (a lowercase domain like shop.example.com)", .{id});
var d = jl.Diag{};
var site = sr.loadSite(c.io, a, c.root, id, &d) catch return out.fail(c.io, 2, "usage", "no site {s} (or its config does not load)", .{id});
const target = c.args.get("target") orelse site.host.target;
var known = false;
for (cl.TARGETS) |t| if (std.mem.eql(u8, t, target)) {
known = true;
};
if (!known) return out.fail(c.io, 2, "usage", "--target must be one of pages workers netlify nginx apache s3 github-pages plain, got '{s}'", .{target});
const zip_path = c.args.get("out") orelse (std.fs.path.join(a, &.{ c.root, CF.exports, std.fmt.allocPrint(a, "{s}-{s}.zip", .{ id, target }) catch return 1 }) catch return 1);
if (c.dry) {
out.say(c.io, "dry-run: {s} would be built for {s} and packed into {s}", .{ id, target, zip_path });
return 0;
}
if (!c.lock(&code)) return code;
defer c.done();
const exp_dir = std.fs.path.join(a, &.{ c.root, ".cache", id, "export", "deploy" }) catch return 1;
const r = br.buildSite(c.io, a, c.cfg, c.root, id, c.nowS(), .{ .target = target, .out_dir = exp_dir });
for (r.warns) |w| out.err(c.io, "warn: {s}: {s}", .{ id, w });
if (!r.ok) return out.fail(c.io, r.code, r.class, "{s}: {s}", .{ id, r.msg });
var list: std.ArrayListUnmanaged(zp.Entry) = .empty;
const max = @as(usize, c.cfg.max_file_mib) << 20;
addTree(a, c.io, &list, exp_dir, "deploy/", max) catch |e| return out.fail(c.io, 1, "down", "cannot read the export build: {s}", .{@errorName(e)});
const host_dir = std.mem.concat(a, u8, &.{ exp_dir, "-host" }) catch return 1;
var host_files: std.ArrayListUnmanaged([]const u8) = .empty;
for (fa.list(c.io, a, host_dir, &.{}) catch &.{}) |h| host_files.append(a, h.rel) catch {};
addTree(a, c.io, &list, host_dir, "host/", max) catch return 1;
site.host.target = target;
list.append(a, .{ .name = "site/00-config-site.json", .data = sc.render(a, site) catch return 1 }) catch return 1;
addTree(a, c.io, &list, sr.sitePath(a, c.root, id, "source") catch return 1, "site/source/", max) catch |e| return out.fail(c.io, 1, "down", "cannot read the source: {s}", .{@errorName(e)});
if (fa.readOpt(c.io, a, sr.urlsPath(a, c.root, id) catch return 1, CF.max) catch null) |u| list.append(a, .{ .name = "site/00-urls.json", .data = u }) catch return 1;
list.append(a, .{ .name = "MIGRATE.md", .data = md.text(a, site, target, host_files.items) catch return 1 }) catch return 1;
std.mem.sort(zp.Entry, list.items, {}, struct {
fn lt(_: void, x: zp.Entry, y: zp.Entry) bool {
return std.mem.lessThan(u8, x.name, y.name);
}
}.lt);
const bytes = zp.write(a, list.items) catch |e| return out.fail(c.io, 1, "down", "cannot pack the zip: {s}", .{@errorName(e)});
if (fa.exists(c.io, zip_path)) {
const m = tm.batch(c.io, a, c.cfg, c.root, id, std.fs.path.dirname(zip_path) orelse ".", &.{std.fs.path.basename(zip_path)}, c.nowS());
if (m.failed > 0) return out.fail(c.io, 1, "down", "the old {s} could not be moved to the trash", .{zip_path});
}
fa.writeAtomic(c.io, a, zip_path, bytes) catch |e| return out.fail(c.io, 1, "down", "cannot write {s}: {s}", .{ zip_path, @errorName(e) });
out.say(c.io, "ok: exported {s} for {s}: {d} files, {d} bytes -> {s}", .{ id, target, list.items.len, bytes.len, zip_path });
return 0;
}
pub fn importCmd(init: std.process.Init, rest: []const []const u8) u8 {
var code: u8 = 0;
const c = ctxm.open(init, rest, .root, &code) orelse return code;
const a = c.a;
const zip_path = c.args.at(0) orelse return out.fail(c.io, 2, "usage", "import needs a zip: ws-site-stat import <file.zip> [--to new.domain]", .{});
const max = @as(usize, c.cfg.max_file_mib) << 20;
const bytes = fa.read(c.io, a, zip_path, max * 16) catch |e| return out.fail(c.io, 2, "usage", "cannot read {s}: {s}", .{ zip_path, @errorName(e) });
const entries = zp.read(a, bytes, max) catch |e| return out.fail(c.io, 2, "usage", "{s} is not a ws-site-stat export zip ({s})", .{ zip_path, @errorName(e) });
var cfg_text: ?[]const u8 = null;
for (entries) |e| if (std.mem.eql(u8, e.name, "site/00-config-site.json")) {
cfg_text = e.data;
};
var d = jl.Diag{};
var site = sc.parse(a, cfg_text orelse return out.fail(c.io, 2, "usage", "{s} has no site/00-config-site.json", .{zip_path}), &d) catch {
var b: [512]u8 = undefined;
return out.fail(c.io, 2, "config", "the zip's site config does not load: {s}", .{d.text(&b)});
};
const id = c.args.get("to") orelse site.domain.primary;
if (!sc.hostOk(id)) return out.fail(c.io, 2, "usage", "'{s}' is not a lowercase domain", .{id});
var rd = jl.Diag{};
const old_rows = sr.load(c.io, a, c.root, &rd) catch {
var b: [512]u8 = undefined;
return out.fail(c.io, 2, "config", "the site list 00-config-sites.json does not load: {s}\nfix: correct it first; nothing was imported", .{rd.text(&b)});
};
if (dm.taken(c.io, a, c.root, id) catch |e| return out.fail(c.io, 1, "down", "cannot check if {s} is free: {s}", .{ id, @errorName(e) })) |who| return out.fail(c.io, 2, "usage", "{s} is already used by {s} in this account\nfix: pass --to <another domain>", .{ id, who });
if (!std.mem.eql(u8, id, site.domain.primary)) {
if (std.mem.eql(u8, site.domain.brand, site.domain.primary)) site.domain.brand = id;
site.domain.primary = id;
site.domain.aliases = &.{};
site.domain.canonical = "";
site.stage = .{};
site.host.project = sn.projectOf(a, id) catch return 1;
}
var files: usize = 0;
for (entries) |e| {
if (std.mem.startsWith(u8, e.name, "site/source/") or std.mem.eql(u8, e.name, "site/00-urls.json")) files += 1;
}
if (c.dry) {
out.say(c.io, "dry-run: {s} would become site {s} ({d} files, off); nothing written", .{ zip_path, id, files + 1 });
return 0;
}
if (!c.lock(&code)) return code;
defer c.done();
const dir = sr.siteDir(a, c.root, id) catch return 1;
for (entries) |e| {
if (!(std.mem.startsWith(u8, e.name, "site/source/") or std.mem.eql(u8, e.name, "site/00-urls.json"))) continue;
fa.writeAtomic(c.io, a, fa.under(a, dir, e.name[5..]) catch return 1, e.data) catch |er| return out.fail(c.io, 1, "down", "cannot write {s}: {s}", .{ e.name, @errorName(er) });
}
fa.writeAtomic(c.io, a, sr.cfgPath(a, c.root, id) catch return 1, sc.render(a, site) catch return 1) catch return out.fail(c.io, 1, "down", "cannot write the site config", .{});
var rows: std.ArrayListUnmanaged(sr.Row) = .empty;
rows.appendSlice(a, old_rows) catch return 1;
rows.append(a, .{ .id = id, .enabled = false }) catch return 1;
sr.save(c.io, a, c.root, rows.items) catch return out.fail(c.io, 1, "down", "cannot save the site list", .{});
out.say(c.io, "ok: imported {s} as {s} ({d} files), switched off (run: ws-site-stat on {s}, then ws-site-stat build --site {s})", .{ zip_path, id, files + 1, id, id });
return 0;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
