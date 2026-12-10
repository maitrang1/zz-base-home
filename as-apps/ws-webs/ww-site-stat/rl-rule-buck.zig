// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Make S3 website cache, type and routing rules
// Flo: outputs > s3-meta.json (key, cache_control, content_type) > folder-style redirects -> s3-routing-rules.json (max from limits) > the rest -> s3-redirects.json > alias/www -> s3-hosts.json
// I/O: Bld, rule Model > host files s3-meta.json, s3-routing-rules.json, s3-redirects.json, s3-hosts.json
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const rm = @import("rl-rule-mode.zig");
pub const cl = @import("cf-conf-load.zig");
pub const TYPES = [_][2][]const u8{ .{ ".html", "text/html; charset=utf-8" }, .{ ".css", "text/css; charset=utf-8" }, .{ ".js", "text/javascript; charset=utf-8" }, .{ ".mjs", "text/javascript; charset=utf-8" }, .{ ".json", "application/json" }, .{ ".xml", "application/xml" }, .{ ".txt", "text/plain; charset=utf-8" }, .{ ".svg", "image/svg+xml" }, .{ ".png", "image/png" }, .{ ".jpg", "image/jpeg" }, .{ ".jpeg", "image/jpeg" }, .{ ".gif", "image/gif" }, .{ ".webp", "image/webp" }, .{ ".avif", "image/avif" }, .{ ".ico", "image/x-icon" }, .{ ".woff2", "font/woff2" }, .{ ".woff", "font/woff" }, .{ ".mp4", "video/mp4" }, .{ ".webm", "video/webm" }, .{ ".mp3", "audio/mpeg" }, .{ ".pdf", "application/pdf" }, .{ ".csv", "text/csv; charset=utf-8" } };
pub fn contentType(rel: []const u8) []const u8 {
for (TYPES) |t| if (std.ascii.endsWithIgnoreCase(rel, t[0])) return t[1];
return "application/octet-stream";
}
pub const Meta = struct { key: []const u8, cache_control: []const u8, content_type: []const u8 };
pub const Cond = struct { KeyPrefixEquals: []const u8 };
pub const Red = struct { HostName: []const u8, Protocol: []const u8 = "https", ReplaceKeyPrefixWith: ?[]const u8 = null, ReplaceKeyWith: ?[]const u8 = null, HttpRedirectCode: []const u8 };
pub const Rule = struct { Condition: Cond, Redirect: Red };
pub const ObjRed = struct { key: []const u8, location: []const u8 };
pub const HostB = struct { bucket: []const u8, redirect_all_to_host: []const u8, protocol: []const u8 = "https" };
pub fn render(b: *bc.Bld, m: rm.Model) !void {
const a = b.a;
var meta: std.ArrayListUnmanaged(Meta) = .empty;
for (b.outs.files.items) |f| {
if (f.class == .host) continue;
const cc = if (f.class == .asset) m.asset_cache else if (f.class == .html) m.html_cache else m.media_cache;
try meta.append(a, .{ .key = f.rel, .cache_control = cc, .content_type = contentType(f.rel) });
}
std.mem.sort(Meta, meta.items, {}, struct {
fn lt(_: void, x: Meta, y: Meta) bool {
return std.mem.lessThan(u8, x.key, y.key);
}
}.lt);
const max_rules = cl.hostLimit(b.cfg.limits, "s3").routing_rules;
var rules: std.ArrayListUnmanaged(Rule) = .empty;
var objs: std.ArrayListUnmanaged(ObjRed) = .empty;
for (m.redirects) |r| {
var code_buf: [3]u8 = undefined;
const code = try a.dupe(u8, std.fmt.bufPrint(&code_buf, "{d}", .{r.code}) catch "301");
const absolute = r.to[0] != '/';
const to_key = if (absolute) r.to else r.to[1..];
if (std.mem.endsWith(u8, r.from, "/*") and (max_rules == 0 or rules.items.len < max_rules) and !absolute) {
const pre = r.from[1 .. r.from.len - 1];
const repl = try std.mem.replaceOwned(u8, a, to_key, ":splat", "");
try rules.append(a, .{ .Condition = .{ .KeyPrefixEquals = pre }, .Redirect = .{ .HostName = m.primary_host, .ReplaceKeyPrefixWith = repl, .HttpRedirectCode = code } });
} else if (std.mem.endsWith(u8, r.from, "/") and (max_rules == 0 or rules.items.len < max_rules) and !absolute) {
try rules.append(a, .{ .Condition = .{ .KeyPrefixEquals = r.from[1..] }, .Redirect = .{ .HostName = m.primary_host, .ReplaceKeyWith = to_key, .HttpRedirectCode = code } });
} else {
const key = if (std.mem.endsWith(u8, r.from, "/")) try std.mem.concat(a, u8, &.{ r.from[1..], "index.html" }) else r.from[1..];
try objs.append(a, .{ .key = key, .location = r.to });
}
}
var hosts: std.ArrayListUnmanaged(HostB) = .empty;
for (m.hosts) |h| try hosts.append(a, .{ .bucket = h.host, .redirect_all_to_host = m.primary_host });
const opts: std.json.Stringify.Options = .{ .whitespace = .indent_2, .emit_null_optional_fields = false };
try b.outs.add("s3-meta.json", try std.json.Stringify.valueAlloc(a, meta.items, opts), "rules", .host, "rules");
try b.outs.add("s3-routing-rules.json", try std.json.Stringify.valueAlloc(a, rules.items, opts), "rules", .host, "rules");
try b.outs.add("s3-redirects.json", try std.json.Stringify.valueAlloc(a, objs.items, opts), "rules", .host, "rules");
if (hosts.items.len > 0) try b.outs.add("s3-hosts.json", try std.json.Stringify.valueAlloc(a, hosts.items, opts), "rules", .host, "rules");
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
