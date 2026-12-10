// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed, strict, validated settings of one site
// Flo: text > json-load.parse(Site) > validate every field (host names, enums, env-var NAMES, numbers) > Site ; helpers: origin(), langList()
// I/O: arena, site config text > Site or error + json-load.Diag
// ===================================================================
pub const std = @import("std");
pub const jl = @import("pa-json-load.zig");
pub const cl = @import("cf-conf-load.zig");
pub const clk = @import("ti-cloc-util.zig");
pub const fa = @import("fs-file-atom.zig");
pub const CF = .{ .width_min = @as(u32, 16), .width_max = @as(u32, 8192), .per_page_max = @as(u32, 500) };
pub const Domain = struct { primary: []const u8 = "", aliases: []const []const u8 = &.{}, www: []const u8 = "none", canonical: []const u8 = "", brand: []const u8 = "", name: []const u8 = "" };
pub const HostOpts = struct { compatibility_date: []const u8 = "2026-10-01", bucket: []const u8 = "", region: []const u8 = "", server_root: []const u8 = "/var/www/site" };
pub const Host = struct { target: []const u8 = "pages", project: []const u8 = "", base_path: []const u8 = "", options: HostOpts = .{} };
pub const Stage = struct { enabled: bool = false, domain: []const u8 = "" };
pub const Langs = struct { default: []const u8 = "en", list: []const []const u8 = &.{} };
pub const Cache = struct { html_s: u32 = 0, asset_s: u32 = 86400 };
pub const Security = struct { csp: []const u8 = "off", csp_value: []const u8 = "default-src 'self'; img-src 'self' data: https:; media-src 'self' https:; frame-src https:; style-src 'self' 'unsafe-inline'; script-src 'self' 'unsafe-inline'", hsts: bool = false, referrer: []const u8 = "strict-origin-when-cross-origin", permissions_deny: []const []const u8 = &.{ "camera", "microphone", "geolocation" } };
pub const Media = struct { encoder: []const u8 = "auto", widths: []const u32 = &.{ 480, 960, 1600 }, formats: []const []const u8 = &.{"webp"} };
pub const Markdown = struct { raw_html: bool = true };
pub const Org = struct { name: []const u8 = "", logo: []const u8 = "", same_as: []const []const u8 = &.{} };
pub const Seo = struct { feeds: bool = true, og_default: []const u8 = "", description: []const u8 = "", org: Org = .{} };
pub const PerType = struct { strings: []const u8 = "", posts: []const u8 = "", pages: []const u8 = "" };
pub const Translate = struct { provider: []const u8 = "", fallback: []const u8 = "", model: []const u8 = "", keep: []const []const u8 = &.{}, en_keys: []const []const u8 = &.{ "nav", "contact", "post", "list", "tags", "toc", "search", "lang", "theme", "notfound", "footer", "side", "share", "form" }, per_type: PerType = .{} };
pub const Rebuild = struct { always: []const []const u8 = &.{}, ignore: []const []const u8 = &.{} };
pub const Deploy = struct { git_push: bool = false, token_env: []const u8 = "CLOUDFLARE_API_TOKEN", account_env: []const u8 = "CLOUDFLARE_ACCOUNT_ID", preview_branch: []const u8 = "preview", prod_branch: []const u8 = "main", smoke_base: []const u8 = "", timeout_s: u32 = 600 };
pub const Workers = struct { names: []const []const u8 = &.{}, geo_cookie: bool = false, auto_lang: bool = true };
pub const Social = struct { facebook: []const u8 = "", zalo: []const u8 = "", tiktok: []const u8 = "", youtube: []const u8 = "", messenger: []const u8 = "", instagram: []const u8 = "", x: []const u8 = "", telegram: []const u8 = "", pinterest: []const u8 = "", linkedin: []const u8 = "", snapchat: []const u8 = "", };
pub const Reviews = struct { facebook: []const u8 = "", trustpilot: []const u8 = "", yelp: []const u8 = "" };
pub const Contact = struct { phone: []const u8 = "", tel: []const u8 = "", email: []const u8 = "", review_url: []const u8 = "", reviews: Reviews = .{}, social: Social = .{} };
pub const SIDE_BLOCKS = [_][]const u8{ "contact", "recent", "pages", "archive", "review", "follow", "html", "tags" };
pub const SideHtml = struct { lang: []const u8 = "", title: []const u8 = "", html: []const u8 = "" };
pub const Lists = struct { posts_path: []const u8 = "posts", per_page: u32 = 10, related: u32 = 3, home_recent: u32 = 5, side_recent: u32 = 5, side_blocks: []const []const u8 = &.{ "contact", "review", "follow", "html", "recent", "pages", "archive", "tags" }, side_cols: []const []const []const u8 = &.{} };
pub const Site = struct {
kind: []const u8 = "site",
keep_until: []const u8 = "",
redirect_to: []const u8 = "",
domain: Domain = .{},
host: Host = .{},
stage: Stage = .{},
langs: Langs = .{},
base_js: []const []const u8 = &.{"main.js"},
base_css: []const []const u8 = &.{},
cache: Cache = .{},
security: Security = .{},
media: Media = .{},
markdown: Markdown = .{},
seo: Seo = .{},
translate: Translate = .{},
rebuild: Rebuild = .{},
deploy: Deploy = .{},
workers: Workers = .{},
lists: Lists = .{},
contact: Contact = .{},
posts_order: []const []const u8 = &.{},
pages_order: []const []const u8 = &.{},
side_html: []const SideHtml = &.{},
pub fn origin(s: Site, a: std.mem.Allocator) ![]const u8 {
if (s.domain.canonical.len > 0) return std.mem.trimEnd(u8, s.domain.canonical, "/");
const host = if (std.mem.eql(u8, s.domain.www, "to_www")) try std.mem.concat(a, u8, &.{ "www.", s.domain.primary }) else s.domain.primary;
return std.mem.concat(a, u8, &.{ "https://", host });
}
pub fn langList(s: Site, a: std.mem.Allocator) ![]const []const u8 {
var out: std.ArrayListUnmanaged([]const u8) = .empty;
try out.append(a, s.langs.default);
for (s.langs.list) |l| {
var seen = false;
for (out.items) |o| if (std.mem.eql(u8, o, l)) {
seen = true;
};
if (!seen) try out.append(a, l);
}
return out.toOwnedSlice(a);
}
pub fn isStub(s: Site) bool {
return std.mem.eql(u8, s.kind, "redirect");
}
};
pub const STEPS = [_][]const u8{ "assets", "media", "partials", "i18n", "posts", "pages", "lists", "search", "feeds", "sitemap", "robots", "rules" };
pub const IGNORABLE = [_][]const u8{ "media", "search", "feeds", "sitemap", "robots" };
pub const WWW = [_][]const u8{ "none", "to_apex", "to_www" };
pub const CSP = [_][]const u8{ "off", "report_only", "enforce" };
pub const FORMATS = [_][]const u8{ "webp", "avif" };
pub const ENCODERS = [_][]const u8{ "auto", "none", "cwebp", "ffmpeg" };
pub fn oneOf(v: []const u8, set: []const []const u8) bool {
for (set) |s| if (std.mem.eql(u8, s, v)) return true;
return false;
}
pub fn hostOk(h: []const u8) bool {
if (h.len < 3 or h.len > 253 or std.mem.indexOfScalar(u8, h, '.') == null) return false;
var it = std.mem.splitScalar(u8, h, '.');
while (it.next()) |lab| {
if (lab.len == 0 or lab.len > 63 or lab[0] == '-' or lab[lab.len - 1] == '-') return false;
for (lab) |ch| if (!((ch >= 'a' and ch <= 'z') or (ch >= '0' and ch <= '9') or ch == '-')) return false;
}
return true;
}
pub fn langOk(l: []const u8) bool {
if (l.len < 2 or l.len > 12) return false;
for (l) |ch| if (!((ch >= 'a' and ch <= 'z') or ch == '-')) return false;
return l[0] != '-' and l[l.len - 1] != '-';
}
pub fn nameOk(n: []const u8) bool {
if (n.len == 0 or n.len > 120 or n[0] == '.' or n[0] == '-') return false;
for (n) |ch| if (!((ch >= 'a' and ch <= 'z') or (ch >= '0' and ch <= '9') or ch == '-' or ch == '_' or ch == '.')) return false;
return std.mem.indexOf(u8, n, "..") == null and !fa.isDevice(n);
}
pub fn reservedPath(s: Site) bool {
const p = s.lists.posts_path;
for ([_][]const u8{ "pages", "tags", "archive", "search", "media", "assets", "host", "api" }) |r| if (std.mem.eql(u8, p, r)) return true;
if (std.mem.eql(u8, p, s.langs.default)) return true;
for (s.langs.list) |l| if (std.mem.eql(u8, p, l)) return true;
return false;
}
pub fn bad(d: *jl.Diag, key: []const u8, why: []const u8) error{ConfigValue} {
d.key = key;
d.why = why;
return error.ConfigValue;
}
pub const zvali1 = @import("cf-site-vali.zig");
pub const validate = zvali1.validate;
pub const parse = zvali1.parse;
pub const render = zvali1.render;
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
