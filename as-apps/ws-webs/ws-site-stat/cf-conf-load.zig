// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Load app settings and host limits from JSON files
// Flo: text > json-load.parse(Config) > limits key refused > validate ranges, env-var NAMES, provider kinds, URLs > Config ; parseLimits(so-host-limi.json) > Limits
// I/O: arena, config file text > Config or error + json-load.Diag
// ===================================================================
pub const std = @import("std");
pub const jl = @import("pa-json-load.zig");
pub const CF = .{ .jobs_max = @as(u8, 16), .timeout_max = @as(u32, 600), .budget_max = @as(u32, 86000), .file_mib_max = @as(u32, 1024) };
pub const Encoders = struct { cwebp: []const u8 = "cwebp", avifenc: []const u8 = "avifenc", ffmpeg: []const u8 = "ffmpeg" };
pub const Trash = struct { exe: []const u8 = "", repo: []const u8 = "", dir: []const u8 = "" };
pub const Provider = struct { name: []const u8, kind: []const u8 = "openai", base_url: []const u8, model: []const u8 = "", key_env: []const u8 = "", timeout_s: u32 = 120 };
pub const HostLimit = struct { files: u32 = 0, file_mib: u32 = 0, header_rules: u32 = 0, header_chars: u32 = 0, redirects_static: u32 = 0, redirects_dynamic: u32 = 0, routing_rules: u32 = 0, site_mib: u32 = 0 };
pub const Dns = struct {
pages: []const []const u8 = &.{"CNAME {host} {project}.pages.dev"},
workers: []const []const u8 = &.{"Workers custom domain: add {host} in the Worker's settings (zone must use Cloudflare nameservers)"},
netlify: []const []const u8 = &.{"CNAME {host} {project}.netlify.app (apex: ALIAS {host} apex-loadbalancer.netlify.com)"},
nginx: []const []const u8 = &.{"A {host} <your server IPv4>", "AAAA {host} <your server IPv6>"},
apache: []const []const u8 = &.{"A {host} <your server IPv4>", "AAAA {host} <your server IPv6>"},
s3: []const []const u8 = &.{"CNAME {host} <your CloudFront or S3 website endpoint>"},
github_pages: []const []const u8 = &.{ "A {host} 185.199.108.153", "A {host} 185.199.109.153", "A {host} 185.199.110.153", "A {host} 185.199.111.153" },
plain: []const []const u8 = &.{"point {host} at the server that serves the files"},
};
pub const Limits = struct {
as_of: []const u8 = "2026-10-25",
dns: Dns = .{},
warn_pct: u8 = 80,
sitemap_urls: u32 = 50000,
sitemap_mib: u32 = 50,
pages: HostLimit = .{ .files = 20000, .file_mib = 25, .header_rules = 100, .header_chars = 2000, .redirects_static = 2000, .redirects_dynamic = 100 },
workers: HostLimit = .{ .files = 20000, .file_mib = 25, .header_rules = 100, .header_chars = 2000, .redirects_static = 2000, .redirects_dynamic = 100 },
netlify: HostLimit = .{},
nginx: HostLimit = .{},
apache: HostLimit = .{},
s3: HostLimit = .{ .routing_rules = 50 },
github_pages: HostLimit = .{ .site_mib = 1024 },
plain: HostLimit = .{},
};
pub const Config = struct {
account_root: []const u8 = "",
jobs: u8 = 2,
serve_port: u16 = 8080,
wrangler_path: []const u8 = "wrangler",
encoder_paths: Encoders = .{},
net_timeout_s: u32 = 20,
run_budget_s: u32 = 1800,
max_file_mib: u32 = 64,
kit_dir: []const u8 = "",
secrets_dir: []const u8 = "~/.zz-base-home-secr/as-apps/ws-webs/ws-site-stat",
trash: Trash = .{},
translate_providers: []const Provider = &.{},
limits: Limits = .{},
};
pub const TARGETS = [_][]const u8{ "pages", "workers", "netlify", "nginx", "apache", "s3", "github-pages", "plain" };
pub fn dnsOf(l: Limits, target: []const u8) []const []const u8 {
inline for (.{ .{ "pages", "pages" }, .{ "workers", "workers" }, .{ "netlify", "netlify" }, .{ "nginx", "nginx" }, .{ "apache", "apache" }, .{ "s3", "s3" }, .{ "github-pages", "github_pages" } }) |p| {
if (std.mem.eql(u8, target, p[0])) return @field(l.dns, p[1]);
}
return l.dns.plain;
}
pub fn hostLimit(l: Limits, target: []const u8) HostLimit {
if (std.mem.eql(u8, target, "pages")) return l.pages;
if (std.mem.eql(u8, target, "workers")) return l.workers;
if (std.mem.eql(u8, target, "netlify")) return l.netlify;
if (std.mem.eql(u8, target, "nginx")) return l.nginx;
if (std.mem.eql(u8, target, "apache")) return l.apache;
if (std.mem.eql(u8, target, "s3")) return l.s3;
if (std.mem.eql(u8, target, "github-pages")) return l.github_pages;
return l.plain;
}
pub fn envName(s: []const u8) bool {
if (s.len == 0 or s.len > 64) return false;
if (s[0] >= '0' and s[0] <= '9') return false;
for (s) |ch| if (!((ch >= 'A' and ch <= 'Z') or (ch >= '0' and ch <= '9') or ch == '_')) return false;
return true;
}
pub fn loopback(u: []const u8) bool {
const rest = if (std.mem.startsWith(u8, u, "http://")) u[7..] else if (std.mem.startsWith(u8, u, "https://")) u[8..] else return false;
const end = std.mem.indexOfAny(u8, rest, "/") orelse rest.len;
const hp = rest[0..end];
const host = if (std.mem.startsWith(u8, hp, "[")) hp[0 .. (std.mem.indexOfScalar(u8, hp, ']') orelse return false) + 1] else hp[0 .. std.mem.indexOfScalar(u8, hp, ':') orelse hp.len];
return std.mem.eql(u8, host, "127.0.0.1") or std.ascii.eqlIgnoreCase(host, "localhost") or std.mem.eql(u8, host, "[::1]");
}
pub fn urlOk(u: []const u8) bool {
const rest = if (std.mem.startsWith(u8, u, "https://")) u[8..] else if (std.mem.startsWith(u8, u, "http://")) u[7..] else return false;
if (rest.len == 0) return false;
const end = std.mem.indexOfScalar(u8, rest, '/') orelse rest.len;
return std.mem.indexOfAny(u8, rest[0..end], "@?# \\") == null and std.mem.indexOfAny(u8, u, " \t\r\n") == null;
}
pub fn bad(d: *jl.Diag, key: []const u8, why: []const u8) error{ConfigValue} {
d.key = key;
d.why = why;
return error.ConfigValue;
}
pub fn validate(c: Config, d: *jl.Diag) !void {
if (c.jobs < 1 or c.jobs > CF.jobs_max) return bad(d, "jobs", "must be 1-16 for key");
if (c.net_timeout_s < 1 or c.net_timeout_s > CF.timeout_max) return bad(d, "net_timeout_s", "must be 1-600 for key");
if (c.run_budget_s < 60 or c.run_budget_s > CF.budget_max) return bad(d, "run_budget_s", "must be 60-86000 (below the hub tmoS) for key");
if (c.max_file_mib < 1 or c.max_file_mib > CF.file_mib_max) return bad(d, "max_file_mib", "must be 1-1024 for key");
if (c.wrangler_path.len == 0) return bad(d, "wrangler_path", "must not be empty for key");
if (c.secrets_dir.len == 0) return bad(d, "secrets_dir", "must not be empty (default ~/.zz-base-home-secr/as-apps/ws-webs/ws-site-stat) for key");
for (c.translate_providers, 0..) |p, i| {
if (p.name.len == 0) return bad(d, "translate_providers.name", "must not be empty for key");
if (!std.mem.eql(u8, p.kind, "openai") and !std.mem.eql(u8, p.kind, "nllb")) return bad(d, "translate_providers.kind", "must be openai or nllb for key");
if (!urlOk(p.base_url)) return bad(d, "translate_providers.base_url", "must be a plain http(s) URL for key");
if (p.key_env.len > 0 and !envName(p.key_env)) return bad(d, "translate_providers.key_env", "must name an env var (A-Z 0-9 _), never hold the key itself, for key");
if (p.key_env.len > 0 and std.mem.startsWith(u8, p.base_url, "http://") and !loopback(p.base_url)) return bad(d, "translate_providers.base_url", "must be https:// when key_env is set (http:// only for 127.0.0.1 or localhost) for key");
if (p.timeout_s < 1 or p.timeout_s > CF.timeout_max) return bad(d, "translate_providers.timeout_s", "must be 1-600 for key");
for (c.translate_providers[0..i]) |q| if (std.mem.eql(u8, q.name, p.name)) return bad(d, "translate_providers.name", "is used twice for key");
}
}
pub fn clkDay(s: []const u8) bool {
return @import("ti-cloc-util.zig").parse(s) != null and s.len == 10;
}
pub fn parse(a: std.mem.Allocator, text: []const u8, d: *jl.Diag) !Config {
const c = try jl.parse(Config, a, text, d);
if (std.mem.indexOf(u8, text, "\"limits\"") != null) {
const v = std.json.parseFromSliceLeaky(std.json.Value, a, if (std.mem.startsWith(u8, text, "\xEF\xBB\xBF")) text[3..] else text, .{}) catch null;
if (v) |obj| if (obj == .object and obj.object.contains("limits")) return bad(d, "limits", "moved to so-host-limi.json beside aa-conf-main.json; remove it from aa-conf-main.json:");
}
try validate(c, d);
return c;
}
pub fn parseLimits(a: std.mem.Allocator, text: []const u8, d: *jl.Diag) !Limits {
const l = try jl.parse(Limits, a, text, d);
if (l.warn_pct < 1 or l.warn_pct > 100) return bad(d, "warn_pct", "must be 1-100 for key");
if (!clkDay(l.as_of)) return bad(d, "as_of", "must be a YYYY-MM-DD date for key");
return l;
}
pub fn provider(c: Config, name: []const u8) ?Provider {
for (c.translate_providers) |p| if (std.mem.eql(u8, p.name, name)) return p;
return null;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
