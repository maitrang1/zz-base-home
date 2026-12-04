// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Make GitHub Pages redirect stubs
// Flo: model > .nojekyll > per exact redirect: <from>/index.html stub (skipped when a real page already uses that path) > lost features listed later in MIGRATE.md
// I/O: Bld, rule Model > outputs .nojekyll and redirect stub pages
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const rm = @import("rl-rule-mode.zig");
pub const he = @import("ec-html-esca.zig");
pub fn stubPage(a: std.mem.Allocator, to: []const u8, keep_path: bool) ![]const u8 {
const t = try he.esc(a, to);
const js_to = try std.json.Stringify.valueAlloc(a, to, .{});
const js = if (keep_path) try std.mem.concat(a, u8, &.{ "location.replace(", js_to, ".replace(/\\/$/, '') + location.pathname + location.search + location.hash);" }) else try std.mem.concat(a, u8, &.{ "location.replace(", js_to, " + location.search + location.hash);" });
return std.mem.concat(a, u8, &.{ "<!doctype html>\n<html><head><meta charset=\"utf-8\"><title>Moved</title>\n<link rel=\"canonical\" href=\"", t, "\">\n<meta name=\"robots\" content=\"noindex\">\n<meta http-equiv=\"refresh\" content=\"0; url=", t, "\">\n<script>", js, "</script>\n</head><body><p>This page has moved: <a href=\"", t, "\">", t, "</a></p></body></html>\n" });
}
pub fn render(b: *bc.Bld, m: rm.Model) !void {
const a = b.a;
try b.outs.add(".nojekyll", "", "rules", .data, "rules");
for (m.redirects) |r| {
if (std.mem.indexOfAny(u8, r.from, "*:") != null) {
b.warn("github-pages: redirect {s} has a splat or placeholder and cannot be made into a page (skipped)", .{r.from});
continue;
}
var from = r.from;
if (b.base.len > 0 and std.mem.startsWith(u8, from, b.base)) from = from[b.base.len..];
const rel = if (std.mem.endsWith(u8, from, "/")) try std.mem.concat(a, u8, &.{ from[1..], "index.html" }) else if (std.mem.endsWith(u8, from, ".html")) from[1..] else try std.mem.concat(a, u8, &.{ from[1..], "/index.html" });
if (b.outs.has(rel)) {
b.warn("github-pages: redirect {s} skipped, a real page uses that path", .{r.from});
continue;
}
const to = if (r.to[0] == '/') try std.mem.concat(a, u8, &.{ b.origin, r.to }) else r.to;
try b.outs.add(rel, try stubPage(a, to, false), "rules", .html, "source/redirects.json");
}
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
