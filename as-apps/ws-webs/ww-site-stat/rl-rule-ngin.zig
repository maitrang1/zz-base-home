// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Make an nginx config for the site
// Flo: model > main server { headers (repeated per location: nginx does not inherit add_header) ; /assets/ immutable ; redirects ; try_files } > alias/www/http servers (exact one-hop paths first, then everything) > host/nginx.conf
// I/O: Bld, rule Model > host file nginx.conf
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const rm = @import("rl-rule-mode.zig");
pub fn headerLines(a: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), m: rm.Model, indent: []const u8) !void {
for (m.headers[0].headers) |h| try out.print(a, "{s}add_header {s} \"{s}\" always;\n", .{ indent, h.name, h.value });
}
pub fn regexEsc(a: std.mem.Allocator, s: []const u8) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
for (s) |ch| {
if (!std.ascii.isAlphanumeric(ch) and ch != '/' and ch != '-' and ch != '_') try out.append(a, '\\');
try out.append(a, ch);
}
return out.toOwnedSlice(a);
}
pub fn redirect(a: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), r: rm.Redirect) !void {
const kind: []const u8 = if (r.code == 301 or r.code == 308) "permanent" else "redirect";
if (std.mem.endsWith(u8, r.from, "/*")) {
const pre = r.from[0 .. r.from.len - 1];
const to = try std.mem.replaceOwned(u8, a, r.to, ":splat", "$1");
try out.print(a, "    location ^~ {s} {{ rewrite ^{s}(.*)$ {s} {s}; }}\n", .{ pre, try regexEsc(a, pre), to, kind });
} else if (std.mem.indexOfAny(u8, r.from, "*:") != null) {
try out.print(a, "    # not converted (placeholder rule): {s} {s} {d}\n", .{ r.from, r.to, r.code });
} else try out.print(a, "    location = {s} {{ return {d} {s}; }}\n", .{ r.from, r.code, r.to });
}
pub fn text(b: *bc.Bld, m: rm.Model) ![]const u8 {
const a = b.a;
var out: std.ArrayListUnmanaged(u8) = .empty;
try out.print(a, "# website: nginx config for {s} (generated - edit the site config, not this file)\n", .{b.id});
try out.appendSlice(a, "# put the files of deploy/ into the root folder below; add your own TLS lines (ssl_certificate ...)\n\n");
try out.print(a, "server {{\n    listen 443 ssl;\n    server_name {s};\n    root {s};\n    index index.html;\n    error_page 404 {s};\n", .{ m.primary_host, b.site.host.options.server_root, b.path("/404.html") });
try headerLines(a, &out, m, "    ");
try out.print(a, "    add_header Cache-Control \"{s}\" always;\n", .{m.html_cache});
for (m.redirects) |r| try redirect(a, &out, r);
try out.print(a, "    location ^~ {s} {{\n", .{b.path("/assets/")});
try headerLines(a, &out, m, "        ");
try out.print(a, "        add_header Cache-Control \"{s}\" always;\n    }}\n", .{m.asset_cache});
try out.print(a, "    location ^~ {s} {{\n", .{b.path("/media/")});
try headerLines(a, &out, m, "        ");
try out.print(a, "        add_header Cache-Control \"{s}\" always;\n    }}\n", .{m.media_cache});
try out.appendSlice(a, "    location / { try_files $uri $uri/ =404; }\n}\n");
try out.print(a, "\nserver {{\n    listen 80;\n    server_name {s}", .{m.primary_host});
for (m.hosts) |h| try out.print(a, " {s}", .{h.host});
try out.print(a, ";\n    return 301 {s}$request_uri;\n}}\n", .{m.origin});
if (m.hosts.len > 0) {
try out.appendSlice(a, "\nserver {\n    listen 443 ssl;\n    server_name");
for (m.hosts) |h| try out.print(a, " {s}", .{h.host});
try out.appendSlice(a, ";\n");
var seen: std.StringHashMapUnmanaged(void) = .empty;
for (m.direct) |d| {
if ((try seen.getOrPut(a, d.path)).found_existing) continue;
try out.print(a, "    location = {s} {{ return {d} {s}; }}\n", .{ d.path, d.code, d.to });
}
try out.print(a, "    location / {{ return 301 {s}$request_uri; }}\n}}\n", .{m.origin});
}
return out.toOwnedSlice(a);
}
pub fn render(b: *bc.Bld, m: rm.Model) !void {
try b.outs.add("nginx.conf", try text(b, m), "rules", .host, "rules");
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
