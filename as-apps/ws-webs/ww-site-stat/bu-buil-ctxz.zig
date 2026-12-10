// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Everything one site build shares: settings, folders, strings
// Flo: init(paths, site, target, stage) > steps add outputs and URL rows > fail()/warn() > the writer reads it all
// I/O: io, arena, module Config, Site, account root, site id, options > Bld
// ===================================================================
pub const std = @import("std");
pub const cl = @import("cf-conf-load.zig");
pub const sc = @import("cf-site-conf.zig");
pub const sr = @import("st-site-regi.zig");
pub const os = @import("fs-outp-setz.zig");
pub const ti = @import("bu-toke-inje.zig");
pub const tl = @import("bu-tmpl-load.zig");
pub const il = @import("lc-lang-load.zig");
pub const fa = @import("fs-file-atom.zig");
pub const PageItem = struct { slug: []const u8, lang: []const u8, path: []const u8, title: []const u8, desc: []const u8, date_s: i64 = 0 };
pub const UrlRow = struct { path: []const u8, url: []const u8, lang: []const u8, kind: []const u8, key: []const u8, sitemap: bool = true, lastmod: []const u8 = "" };
pub const Opts = struct { stage: bool = false, target: []const u8 = "", core: bool = false, out_dir: []const u8 = "", dry: bool = false };
pub const Bld = struct {
io: std.Io,
a: std.mem.Allocator,
cfg: cl.Config,
site: sc.Site,
id: []const u8,
root: []const u8,
site_dir: []const u8,
src_dir: []const u8,
out_dir: []const u8,
host_dir: []const u8,
cache_dir: []const u8,
kit_dir: []const u8,
stage: bool,
dry: bool = false,
target: []const u8,
core: bool,
origin: []const u8,
base: []const u8,
i18n: il.I18n,
tpl: tl.Tpl,
outs: os.OutSet,
vars: std.ArrayListUnmanaged(ti.Var) = .empty,
urls: std.ArrayListUnmanaged(UrlRow) = .empty,
warns: std.ArrayListUnmanaged([]const u8) = .empty,
msg: []const u8 = "",
skipped: std.ArrayListUnmanaged([]const u8) = .empty,
home_langs: []const []const u8 = &.{},
blog_langs: []const []const u8 = &.{},
page_langs: []const []const u8 = &.{},
page_items: std.ArrayListUnmanaged(PageItem) = .empty,
sidebars: std.StringHashMapUnmanaged([]const u8) = .empty,
pub fn hasHome(b: *const Bld, lang: []const u8) bool {
for (b.home_langs) |l| if (std.mem.eql(u8, l, lang)) return true;
return false;
}
pub fn hasBlog(b: *const Bld, lang: []const u8) bool {
for (b.blog_langs) |l| if (std.mem.eql(u8, l, lang)) return true;
return false;
}
pub fn homePrefix(b: *const Bld, lang: []const u8) []const u8 {
return if (b.hasHome(lang)) b.i18n.prefix(lang) else "";
}
pub fn postsPath(b: *const Bld) []const u8 {
return b.site.lists.posts_path;
}
pub fn blogPrefix(b: *const Bld, lang: []const u8) []const u8 {
return if (b.hasBlog(lang)) b.i18n.prefix(lang) else "";
}
pub fn pageUrlOf(b: *const Bld, lang: []const u8, slug: []const u8) ?[]const u8 {
var fallback: ?[]const u8 = null;
for (b.page_items.items) |it| {
if (!std.mem.eql(u8, it.slug, slug)) continue;
if (std.mem.eql(u8, it.lang, lang)) return it.path;
if (std.mem.eql(u8, it.lang, b.site.langs.default)) fallback = it.path;
}
return fallback;
}
pub fn pagesPrefix(b: *const Bld, lang: []const u8) ?[]const u8 {
if (b.page_langs.len == 0) return null;
for (b.page_langs) |l| if (std.mem.eql(u8, l, lang)) return b.i18n.prefix(lang);
for (b.page_langs) |l| if (std.mem.eql(u8, l, b.site.langs.default)) return "";
return b.i18n.prefix(b.page_langs[0]);
}
pub fn fail(b: *Bld, comptime fmt: []const u8, args: anytype) error{Build} {
b.msg = std.fmt.allocPrint(b.a, fmt, args) catch "build failed";
return error.Build;
}
pub fn warn(b: *Bld, comptime fmt: []const u8, args: anytype) void {
const m = std.fmt.allocPrint(b.a, fmt, args) catch return;
b.warns.append(b.a, m) catch {};
}
pub fn path(b: *const Bld, p: []const u8) []const u8 {
if (b.base.len == 0) return p;
return std.mem.concat(b.a, u8, &.{ b.base, p }) catch p;
}
pub fn abs(b: *const Bld, p: []const u8) []const u8 {
return std.mem.concat(b.a, u8, &.{ b.origin, b.base, p }) catch p;
}
pub fn ignored(b: *const Bld, step: []const u8) bool {
for (b.site.rebuild.ignore) |s| if (std.mem.eql(u8, s, step)) return true;
if (b.core and (std.mem.eql(u8, step, "media") or std.mem.eql(u8, step, "search") or std.mem.eql(u8, step, "feeds"))) return true;
return false;
}
pub fn always(b: *const Bld, step: []const u8) bool {
for (b.site.rebuild.always) |s| if (std.mem.eql(u8, s, step)) return true;
return false;
}
pub fn skip(b: *Bld, step: []const u8) void {
b.skipped.append(b.a, step) catch {};
}
pub fn addVar(b: *Bld, k: []const u8, v: []const u8, raw: bool) !void {
try b.vars.append(b.a, .{ .k = k, .v = v, .raw = raw });
}
pub fn srcPath(b: *const Bld, rel: []const u8) ![]u8 {
return fa.under(b.a, b.src_dir, rel);
}
};
pub fn init(io: std.Io, a: std.mem.Allocator, cfg: cl.Config, site: sc.Site, root: []const u8, id: []const u8, o: Opts, msg: *[]const u8) !Bld {
const site_dir = try sr.siteDir(a, root, id);
const src_dir = try std.fs.path.join(a, &.{ site_dir, "source" });
const out_dir = if (o.out_dir.len > 0) o.out_dir else try std.fs.path.join(a, &.{ site_dir, if (o.stage) "deploy-stage" else "deploy" });
const host_dir = if (o.out_dir.len > 0) try std.mem.concat(a, u8, &.{ o.out_dir, "-host" }) else try std.fs.path.join(a, &.{ site_dir, if (o.stage) "host-stage" else "host" });
const cache_dir = try std.fs.path.join(a, &.{ root, ".cache", id });
var s = site;
const origin = if (o.stage) try std.mem.concat(a, u8, &.{ "https://", site.stage.domain }) else try site.origin(a);
if (o.target.len > 0) s.host.target = o.target;
var b = Bld{ .io = io, .a = a, .cfg = cfg, .site = s, .id = id, .root = root, .site_dir = site_dir, .src_dir = src_dir, .out_dir = out_dir, .host_dir = host_dir, .cache_dir = cache_dir, .kit_dir = cfg.kit_dir, .stage = o.stage, .dry = o.dry, .target = s.host.target, .core = o.core, .origin = origin, .base = std.mem.trimEnd(u8, site.host.base_path, "/"), .i18n = undefined, .tpl = .{ .io = io, .a = a, .src_dir = src_dir, .kit_dir = cfg.kit_dir }, .outs = .{ .a = a } };
var bad: []const u8 = "";
b.i18n = il.load(io, a, src_dir, s, cfg.kit_dir, &bad) catch |e| {
msg.* = switch (e) {
error.UnknownLang => try std.fmt.allocPrint(a, "lang '{s}' is not in kit/i18n/langs.json", .{bad}),
error.BadStrings => try std.fmt.allocPrint(a, "strings file {s} is not a JSON object of texts", .{bad}),
else => try std.fmt.allocPrint(a, "cannot load strings: {s}", .{@errorName(e)}),
};
return error.Build;
};
try b.addVar("site.domain", if (o.stage) site.stage.domain else site.domain.primary, false);
try b.addVar("site.brand", site.domain.brand, false);
try b.addVar("site.origin", origin, false);
try b.addVar("site.base", b.base, false);
try b.addVar("site.lang", site.langs.default, false);
try b.addVar("site.description", site.seo.description, false);
return b;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
