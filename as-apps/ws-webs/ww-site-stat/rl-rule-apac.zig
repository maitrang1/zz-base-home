// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Make an Apache htaccess for the site
// Flo: model > ErrorDocument + DirectoryIndex > Header set (mod_headers) > assets/media cache by path > rewrite: one-hop host+path rows, host rows, https, path redirects > deploy/.htaccess
// I/O: Bld, rule Model > output .htaccess
// ===================================================================
const std = @import("std");
const bc = @import("bu-buil-ctxz.zig");
const rm = @import("rl-rule-mode.zig");
fn hostRe(a: std.mem.Allocator, h: []const u8) ![]const u8 {
return std.mem.replaceOwned(u8, a, h, ".", "\\.");
}
fn pathRe(a: std.mem.Allocator, p: []const u8) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
for (p[1..]) |c| {
if (std.mem.indexOfScalar(u8, ".+?()[]{}^$|\\", c) != null) try out.append(a, '\\');
try out.append(a, c);
}
return out.toOwnedSlice(a);
}
pub fn text(b: *bc.Bld, m: rm.Model) ![]const u8 {
const a = b.a;
var out: std.ArrayListUnmanaged(u8) = .empty;
try out.print(a, "# website: Apache rules for {s} (generated - edit the site config, not this file)\n", .{b.id});
try out.print(a, "ErrorDocument 404 {s}\nDirectoryIndex index.html\nOptions -Indexes\n\n<IfModule mod_headers.c>\n", .{b.path("/404.html")});
for (m.headers[0].headers) |h| try out.print(a, "  Header always set {s} \"{s}\"\n", .{ h.name, h.value });
try out.print(a, "  Header set Cache-Control \"{s}\"\n", .{m.html_cache});
try out.print(a, "  <If \"%{{REQUEST_URI}} =~ m#^{s}#\">\n    Header set Cache-Control \"{s}\"\n  </If>\n", .{ b.path("/assets/"), m.asset_cache });
try out.print(a, "  <If \"%{{REQUEST_URI}} =~ m#^{s}#\">\n    Header set Cache-Control \"{s}\"\n  </If>\n</IfModule>\n\n", .{ b.path("/media/"), m.media_cache });
try out.appendSlice(a, "<IfModule mod_rewrite.c>\nRewriteEngine On\n");
for (m.direct) |d| try out.print(a, "RewriteCond %{{HTTP_HOST}} ^{s}$ [NC]\nRewriteRule ^{s}$ {s} [R={d},L]\n", .{ try hostRe(a, d.host), try pathRe(a, d.path), d.to, d.code });
for (m.hosts) |h| try out.print(a, "RewriteCond %{{HTTP_HOST}} ^{s}$ [NC]\nRewriteRule ^(.*)$ {s}/$1 [R={d},L]\n", .{ try hostRe(a, h.host), h.to_origin, h.code });
try out.print(a, "RewriteCond %{{HTTPS}} !=on\nRewriteRule ^(.*)$ {s}/$1 [R=301,L]\n", .{m.origin});
for (m.redirects) |r| {
if (std.mem.endsWith(u8, r.from, "/*")) {
const pre = try pathRe(a, r.from[0 .. r.from.len - 1]);
const to = try std.mem.replaceOwned(u8, a, r.to, ":splat", "$1");
try out.print(a, "RewriteRule ^{s}(.*)$ {s} [R={d},L]\n", .{ pre, to, r.code });
} else if (std.mem.indexOfAny(u8, r.from, "*:") != null) {
try out.print(a, "# not converted (placeholder rule): {s} {s} {d}\n", .{ r.from, r.to, r.code });
} else try out.print(a, "RewriteRule ^{s}$ {s} [R={d},L]\n", .{ try pathRe(a, r.from), r.to, r.code });
}
try out.appendSlice(a, "</IfModule>\n");
return out.toOwnedSlice(a);
}
pub fn render(b: *bc.Bld, m: rm.Model) !void {
try b.outs.add(".htaccess", try text(b, m), "rules", .data, "rules");
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
