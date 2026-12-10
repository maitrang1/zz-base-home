// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One host-neutral list of header, cache and redirect rules
// Flo: headers (baseline + CSP mode + HSTS opt-in + stage noindex) > cache classes > redirects.json (301/302/307/308 only) > lang redirect > host redirects + combined host+path rows > render(target) > worker when needed
// I/O: Bld (site config, source/redirects.json, outputs) > Model; host files via rule-pages / rule-nginx / rule-apache / rule-s3 / rule-ghpg / wrk-gen
// ===================================================================
const std = @import("std");
const bc = @import("bu-buil-ctxz.zig");
const fa = @import("fs-file-atom.zig");
const jl = @import("pa-json-load.zig");
const rp = @import("rl-rule-page.zig");
const rn = @import("rl-rule-ngin.zig");
const ra = @import("rl-rule-apac.zig");
const rs = @import("rl-rule-buck.zig");
const rg = @import("rl-rule-ghpg.zig");
const wg = @import("bu-work-genz.zig");
const CF = .{ .immutable = "public, max-age=31536000, immutable", .max = @as(usize, 4 << 20) };
pub const Header = struct { name: []const u8, value: []const u8 };
pub const HeaderRule = struct { path: []const u8, headers: []const Header };
pub const Redirect = struct { from: []const u8, to: []const u8, code: u16 = 301 };
pub const HostRedirect = struct { host: []const u8, to_origin: []const u8, code: u16 = 301 };
pub const Direct = struct { host: []const u8, path: []const u8, to: []const u8, code: u16 = 301 };
pub const Model = struct {
headers: []const HeaderRule,
asset_cache: []const u8,
media_cache: []const u8,
html_cache: []const u8,
redirects: []const Redirect,
hosts: []const HostRedirect,
direct: []const Direct,
primary_host: []const u8,
origin: []const u8,
stage: bool,
};
pub const RedirectIn = struct { from: []const u8, to: []const u8, code: u16 = 301 };
pub fn isDynamic(r: Redirect) bool {
return std.mem.indexOfScalar(u8, r.from, '*') != null or std.mem.indexOfScalar(u8, r.from, ':') != null;
}
const FROM_CHARS = "/._~%-*:";
const TO_CHARS = "/._~%-*:?&=+#";
fn charsOk(s: []const u8, extra: []const u8) bool {
for (s) |ch| if (!std.ascii.isAlphanumeric(ch) and std.mem.indexOfScalar(u8, extra, ch) == null) return false;
return true;
}
fn loadRedirects(b: *bc.Bld) ![]const Redirect {
const a = b.a;
const text = (try fa.readOpt(b.io, a, try b.srcPath("redirects.json"), CF.max)) orelse return &.{};
var d = jl.Diag{};
const rows = jl.parse([]RedirectIn, a, text, &d) catch {
var buf: [512]u8 = undefined;
return b.fail("source/redirects.json: {s}", .{d.text(&buf)});
};
var out: std.ArrayListUnmanaged(Redirect) = .empty;
for (rows, 1..) |r, i| {
if (r.code != 301 and r.code != 302 and r.code != 307 and r.code != 308) return b.fail("source/redirects.json row {d}: code {d} is not allowed; only 301 302 307 308 move between hosts (no 200 proxy or rewrite rules)", .{ i, r.code });
if (r.from.len == 0 or r.from[0] != '/' or std.mem.indexOfAny(u8, r.from, " \t\r\n") != null) return b.fail("source/redirects.json row {d}: from must be a path starting with /", .{i});
if (r.to.len == 0 or std.mem.indexOfAny(u8, r.to, " \t\r\n") != null or !(r.to[0] == '/' or std.mem.startsWith(u8, r.to, "https://") or std.mem.startsWith(u8, r.to, "http://"))) return b.fail("source/redirects.json row {d}: to must be a /path or a full https:// URL", .{i});
if (!charsOk(r.from, FROM_CHARS) or !charsOk(r.to, TO_CHARS)) return b.fail("source/redirects.json row {d}: only letters, digits and / . _ ~ % - * : (plus ? & = + # in to) are allowed", .{i});
if (std.mem.eql(u8, r.from, r.to)) return b.fail("source/redirects.json row {d}: from and to are the same (a loop)", .{i});
for (out.items) |o| if (std.mem.eql(u8, o.from, r.from)) return b.fail("source/redirects.json row {d}: {s} is listed twice", .{ i, r.from });
try out.append(a, .{ .from = r.from, .to = r.to, .code = r.code });
}
for (out.items) |r| for (out.items) |q| {
if (std.mem.eql(u8, r.to, q.from)) return b.fail("source/redirects.json: {s} -> {s} -> {s} is a chain; point {s} straight at {s}", .{ r.from, r.to, q.to, r.from, q.to });
};
return out.toOwnedSlice(a);
}
fn hostOf(origin: []const u8) []const u8 {
const s = if (std.mem.indexOf(u8, origin, "://")) |k| origin[k + 3 ..] else origin;
return std.mem.trimEnd(u8, s, "/");
}
pub fn build(b: *bc.Bld) !Model {
const a = b.a;
const s = b.site;
var common: std.ArrayListUnmanaged(Header) = .empty;
try common.append(a, .{ .name = "X-Content-Type-Options", .value = "nosniff" });
try common.append(a, .{ .name = "Referrer-Policy", .value = s.security.referrer });
if (s.security.permissions_deny.len > 0) {
var pp: std.ArrayListUnmanaged(u8) = .empty;
for (s.security.permissions_deny, 0..) |p, i| {
if (i > 0) try pp.appendSlice(a, ", ");
try pp.appendSlice(a, p);
try pp.appendSlice(a, "=()");
}
try common.append(a, .{ .name = "Permissions-Policy", .value = pp.items });
}
if (std.mem.eql(u8, s.security.csp, "off")) {
try common.append(a, .{ .name = "Content-Security-Policy", .value = "frame-ancestors 'self'" });
} else {
const v = try std.mem.concat(a, u8, &.{ s.security.csp_value, "; frame-ancestors 'self'" });
try common.append(a, .{ .name = if (std.mem.eql(u8, s.security.csp, "enforce")) "Content-Security-Policy" else "Content-Security-Policy-Report-Only", .value = v });
}
if (s.security.hsts and !b.stage) try common.append(a, .{ .name = "Strict-Transport-Security", .value = "max-age=31536000" });
if (b.stage) try common.append(a, .{ .name = "X-Robots-Tag", .value = "noindex, nofollow" });
var rules: std.ArrayListUnmanaged(HeaderRule) = .empty;
try rules.append(a, .{ .path = b.path("/*"), .headers = try common.toOwnedSlice(a) });
const media_cache = try std.fmt.allocPrint(a, "public, max-age={d}", .{s.cache.asset_s});
const html_cache = if (s.cache.html_s == 0) "public, max-age=0, must-revalidate" else try std.fmt.allocPrint(a, "public, max-age={d}, must-revalidate", .{s.cache.html_s});
try rules.append(a, .{ .path = b.path("/assets/*"), .headers = try a.dupe(Header, &.{.{ .name = "Cache-Control", .value = CF.immutable }}) });
try rules.append(a, .{ .path = b.path("/media/*"), .headers = try a.dupe(Header, &.{.{ .name = "Cache-Control", .value = media_cache }}) });
var reds: std.ArrayListUnmanaged(Redirect) = .empty;
if (!s.isStub()) {
for (try loadRedirects(b)) |r| try reds.append(a, .{ .from = b.path(r.from), .to = if (r.to[0] == '/') b.path(r.to) else r.to, .code = r.code });
if (b.i18n.langs.len >= 2) {
const d = s.langs.default;
try reds.append(a, .{ .from = b.path(try std.mem.concat(a, u8, &.{ "/", d, "/*" })), .to = b.path("/:splat"), .code = 301 });
try reds.append(a, .{ .from = b.path(try std.mem.concat(a, u8, &.{ "/", d })), .to = b.path("/"), .code = 301 });
}
}
const primary = hostOf(b.origin);
var hosts: std.ArrayListUnmanaged(HostRedirect) = .empty;
if (!b.stage) {
const apex = s.domain.primary;
if (std.mem.eql(u8, s.domain.www, "to_apex")) try hosts.append(a, .{ .host = try std.mem.concat(a, u8, &.{ "www.", apex }), .to_origin = b.origin });
if (std.mem.eql(u8, s.domain.www, "to_www")) try hosts.append(a, .{ .host = apex, .to_origin = b.origin });
for (s.domain.aliases) |al| if (!std.mem.eql(u8, al, primary)) try hosts.append(a, .{ .host = al, .to_origin = b.origin });
}
var direct: std.ArrayListUnmanaged(Direct) = .empty;
for (hosts.items) |h| for (reds.items) |r| {
if (isDynamic(r)) continue;
try direct.append(a, .{ .host = h.host, .path = r.from, .to = if (r.to[0] == '/') try std.mem.concat(a, u8, &.{ b.origin, r.to }) else r.to, .code = r.code });
};
return .{ .headers = try rules.toOwnedSlice(a), .asset_cache = CF.immutable, .media_cache = media_cache, .html_cache = html_cache, .redirects = try reds.toOwnedSlice(a), .hosts = try hosts.toOwnedSlice(a), .direct = try direct.toOwnedSlice(a), .primary_host = primary, .origin = b.origin, .stage = b.stage };
}
pub fn wantsWorker(b: *const bc.Bld) bool {
if (!(std.mem.eql(u8, b.target, "pages") or std.mem.eql(u8, b.target, "workers"))) return false;
return b.i18n.langs.len >= 2 or b.site.workers.names.len > 0;
}
pub fn run(b: *bc.Bld) !void {
const m = try build(b);
const t = b.target;
if (std.mem.eql(u8, t, "pages") or std.mem.eql(u8, t, "workers") or std.mem.eql(u8, t, "netlify")) {
try rp.render(b, m);
} else if (std.mem.eql(u8, t, "nginx")) {
try rn.render(b, m);
} else if (std.mem.eql(u8, t, "apache")) {
try ra.render(b, m);
} else if (std.mem.eql(u8, t, "s3")) {
try rs.render(b, m);
} else if (std.mem.eql(u8, t, "github-pages")) {
try rg.render(b, m);
}
if (wantsWorker(b)) try wg.render(b, m);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
