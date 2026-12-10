// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Validate, parse and render site settings
// Flo: text > json-load.parse(Site) > validate every field (host names, enums, env-var NAMES, numbers) > Site ; helpers: origin(), langList()
// I/O: arena, site config text > Site or error + json-load.Diag
// ===================================================================
pub const std = @import("std");
pub const jl = @import("pa-json-load.zig");
pub const cl = @import("cf-conf-load.zig");
pub const clk = @import("ti-cloc-util.zig");
const zhome = @import("cf-site-conf.zig");
const CF = zhome.CF;
const Social = zhome.Social;
const Reviews = zhome.Reviews;
const SIDE_BLOCKS = zhome.SIDE_BLOCKS;
const Site = zhome.Site;
const STEPS = zhome.STEPS;
const IGNORABLE = zhome.IGNORABLE;
const WWW = zhome.WWW;
const CSP = zhome.CSP;
const FORMATS = zhome.FORMATS;
const ENCODERS = zhome.ENCODERS;
const oneOf = zhome.oneOf;
const hostOk = zhome.hostOk;
const langOk = zhome.langOk;
const nameOk = zhome.nameOk;
const reservedPath = zhome.reservedPath;
const bad = zhome.bad;
pub fn validate(s: Site, d: *jl.Diag) !void {
if (!oneOf(s.kind, &.{ "site", "redirect" })) return bad(d, "kind", "must be site or redirect for key");
if (!hostOk(s.domain.primary)) return bad(d, "domain.primary", "must be a lowercase host name like example.com for key");
for (s.domain.aliases) |al| if (!hostOk(al) or std.mem.eql(u8, al, s.domain.primary)) return bad(d, "domain.aliases", "must be other lowercase host names for key");
for (s.translate.keep) |w| if (w.len == 0 or w.len > 40 or std.mem.indexOfAny(u8, w, "{}\n\"") != null) return bad(d, "translate.keep", "must be short words without braces or quotes for key");
if (!oneOf(s.domain.www, &WWW)) return bad(d, "domain.www", "must be none, to_apex or to_www for key");
if (s.domain.canonical.len > 0 and (!std.mem.startsWith(u8, s.domain.canonical, "https://") or !hostOk(std.mem.trimEnd(u8, s.domain.canonical[8..], "/")))) return bad(d, "domain.canonical", "must be https://<host> for key");
if (s.isStub()) {
if (!hostOk(s.redirect_to)) return bad(d, "redirect_to", "a redirect stub needs the new host name in key");
if (clk.parse(s.keep_until) == null) return bad(d, "keep_until", "a redirect stub needs a YYYY-MM-DD date in key");
}
if (!oneOf(s.host.target, &cl.TARGETS)) return bad(d, "host.target", "must be pages, workers, netlify, nginx, apache, s3, github-pages or plain for key");
if (s.host.project.len > 0 and !nameOk(s.host.project)) return bad(d, "host.project", "must be a-z 0-9 - for key");
if (s.host.base_path.len > 0 and (s.host.base_path[0] != '/' or std.mem.indexOf(u8, s.host.base_path, "..") != null)) return bad(d, "host.base_path", "must start with / for key");
if (clk.parse(s.host.options.compatibility_date) == null) return bad(d, "host.options.compatibility_date", "must be a YYYY-MM-DD date for key");
if (std.mem.eql(u8, s.host.target, "s3") and s.host.options.bucket.len > 0 and !nameOk(s.host.options.bucket)) return bad(d, "host.options.bucket", "must be a plain bucket name for key");
if (s.stage.enabled and (!hostOk(s.stage.domain) or std.mem.eql(u8, s.stage.domain, s.domain.primary))) return bad(d, "stage.domain", "an enabled stage needs its own host name in key");
if (!langOk(s.langs.default)) return bad(d, "langs.default", "must be a lang code like en for key");
for (s.langs.list) |l| if (!langOk(l)) return bad(d, "langs.list", "must hold lang codes like vi for key");
for (s.base_js) |j| if (!nameOk(j) or !std.mem.endsWith(u8, j, ".js")) return bad(d, "base_js", "must list .js file names for key");
for (s.base_css) |c| if (!nameOk(c) or !std.mem.endsWith(u8, c, ".css")) return bad(d, "base_css", "must list .css file names for key");
if (!oneOf(s.security.csp, &CSP)) return bad(d, "security.csp", "must be off, report_only or enforce for key");
if (std.mem.indexOfAny(u8, s.security.csp_value, "\r\n\"\\") != null) return bad(d, "security.csp_value", "must be one line with no \" or \\ for key");
for (s.host.options.server_root) |ch| if (!std.ascii.isAlphanumeric(ch) and std.mem.indexOfScalar(u8, "/._-~", ch) == null) return bad(d, "host.options.server_root", "must be a plain folder path (letters, digits, / . _ - ~) for key");
for (s.security.permissions_deny) |p| if (!nameOk(p)) return bad(d, "security.permissions_deny", "must list feature names for key");
if (!oneOf(s.media.encoder, &ENCODERS)) return bad(d, "media.encoder", "must be auto, none, cwebp or ffmpeg (program paths go in the module aa-conf-main.json encoder_paths) for key");
for (s.media.widths) |w| if (w < CF.width_min or w > CF.width_max) return bad(d, "media.widths", "must be 16-8192 for key");
for (s.media.formats) |f| if (!oneOf(f, &FORMATS)) return bad(d, "media.formats", "must list webp or avif for key");
if (s.seo.og_default.len > 0 and !std.mem.startsWith(u8, s.seo.og_default, "/")) return bad(d, "seo.og_default", "must be a root path like /media/og.png for key");
for (s.rebuild.always) |r| if (!oneOf(r, &STEPS)) return bad(d, "rebuild.always", "names an unknown build step in key");
for (s.rebuild.ignore) |r| if (!oneOf(r, &IGNORABLE)) return bad(d, "rebuild.ignore", "may only list media, search, feeds, sitemap, robots in key");
if (!cl.envName(s.deploy.token_env)) return bad(d, "deploy.token_env", "must name an env var (A-Z 0-9 _), never hold the token, in key");
if (!cl.envName(s.deploy.account_env)) return bad(d, "deploy.account_env", "must name an env var (A-Z 0-9 _) in key");
if (!nameOk(s.deploy.preview_branch)) return bad(d, "deploy.preview_branch", "must be a-z 0-9 - for key");
if (!nameOk(s.deploy.prod_branch) or std.mem.eql(u8, s.deploy.prod_branch, s.deploy.preview_branch)) return bad(d, "deploy.prod_branch", "must be a-z 0-9 - and differ from preview_branch for key");
if (s.deploy.smoke_base.len > 0 and !cl.urlOk(s.deploy.smoke_base)) return bad(d, "deploy.smoke_base", "must be a plain http(s) URL for key");
if (s.deploy.timeout_s < 10 or s.deploy.timeout_s > 3600) return bad(d, "deploy.timeout_s", "must be 10-3600 for key");
for (s.workers.names) |w| if (!nameOk(w)) return bad(d, "workers.names", "must list worker folder names for key");
if (!nameOk(s.lists.posts_path) or s.lists.posts_path.len > 30 or reservedPath(s)) return bad(d, "lists.posts_path", "must be a-z 0-9 - (max 30), not pages tags archive search media assets host api or a language code, for key");
if (s.lists.per_page < 1 or s.lists.per_page > CF.per_page_max) return bad(d, "lists.per_page", "must be 1-500 for key");
for (s.contact.phone) |ch| if (!(std.ascii.isDigit(ch) or std.mem.indexOfScalar(u8, "+ ().-", ch) != null)) return bad(d, "contact.phone", "must be digits with + ( ) . - and spaces for key");
for (s.contact.tel) |ch| if (!(std.ascii.isDigit(ch) or std.mem.indexOfScalar(u8, "+ ().-", ch) != null)) return bad(d, "contact.tel", "must be digits with + ( ) . - and spaces for key");
if (s.contact.email.len > 0 and (std.mem.count(u8, s.contact.email, "@") != 1 or std.mem.indexOfAny(u8, s.contact.email, " \t\r\n\"'<>&?#,;") != null or s.contact.email[0] == '@' or s.contact.email[s.contact.email.len - 1] == '@')) return bad(d, "contact.email", "must be like name@example.com for key");
if (s.contact.review_url.len > 0 and !cl.urlOk(s.contact.review_url)) return bad(d, "contact.review_url", "must be a plain http(s) URL (your Google Maps review link) for key");
inline for (@typeInfo(Social).@"struct".field_names) |nm| {
const u = @field(s.contact.social, nm);
if (u.len > 0 and !cl.urlOk(u)) return bad(d, "contact.social." ++ nm, "must be a plain http(s) URL for key");
}
inline for (@typeInfo(Reviews).@"struct".field_names) |nm| {
const u = @field(s.contact.reviews, nm);
if (u.len > 0 and !cl.urlOk(u)) return bad(d, "contact.reviews." ++ nm, "must be a plain http(s) URL for key");
}
if (s.lists.side_recent > 20) return bad(d, "lists.side_recent", "must be 0-20 for key");
for (s.lists.side_blocks) |n| {
var known = false;
for (SIDE_BLOCKS) |k| if (std.mem.eql(u8, n, k)) {
known = true;
};
if (!known) return bad(d, "lists.side_blocks", "must list contact, recent, pages, archive, review, follow, html, tags for key");
}
if (s.lists.side_cols.len != 0 and s.lists.side_cols.len != 2) return bad(d, "lists.side_cols", "must hold exactly 2 lists, one per column, for key");
for (s.lists.side_cols) |col| for (col) |n| {
var known = false;
for (SIDE_BLOCKS) |k| if (std.mem.eql(u8, n, k)) {
known = true;
};
if (!known) return bad(d, "lists.side_cols", "must list search, recent, pages, archive, review, follow, contact, html, tags for key");
};
for (s.translate.en_keys) |g| if (g.len == 0 or std.mem.indexOfScalar(u8, g, '.') != null) return bad(d, "translate.en_keys", "must list key groups like nav, side, footer (no dots) for key");
for (s.posts_order) |p| if (!nameOk(p)) return bad(d, "posts_order", "must list post slugs for key");
for (s.pages_order) |p| if (!nameOk(p)) return bad(d, "pages_order", "must list page slugs for key");
}
pub fn parse(a: std.mem.Allocator, text: []const u8, d: *jl.Diag) !Site {
const s = try jl.parse(Site, a, text, d);
try validate(s, d);
return s;
}
pub fn render(a: std.mem.Allocator, s: Site) ![]u8 {
const body = try std.json.Stringify.valueAlloc(a, s, .{ .whitespace = .indent_2 });
return std.mem.concat(a, u8, &.{ body, "\n" });
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
