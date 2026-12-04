// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build a redirect-only stub for a moved domain
// Flo: new origin (target site config, else https://redirect_to) > per target: worker (pages/workers) | _redirects (netlify) | server block (nginx) | .htaccess (apache) | redirect-all bucket (s3) | script pages (github-pages, plain) > index.html fallback
// I/O: Bld of a site with kind "redirect" > outputs and host files of the stub
// ===================================================================
const std = @import("std");
const bc = @import("bu-buil-ctxz.zig");
const rm = @import("rl-rule-mode.zig");
const sr = @import("st-site-regi.zig");
const jl = @import("pa-json-load.zig");
const wg = @import("bu-work-genz.zig");
const rg = @import("rl-rule-ghpg.zig");
const rp = @import("rl-rule-page.zig");
pub fn newOrigin(b: *bc.Bld) ![]const u8 {
var d = jl.Diag{};
if (sr.loadSite(b.io, b.a, b.root, b.site.redirect_to, &d)) |t| return try t.origin(b.a) else |_| {}
return std.mem.concat(b.a, u8, &.{ "https://", b.site.redirect_to });
}
pub fn run(b: *bc.Bld) !void {
const a = b.a;
const to = try newOrigin(b);
const t = b.target;
try b.outs.add("index.html", try rg.stubPage(a, try std.mem.concat(a, u8, &.{ to, "/" }), true), "rules", .html, "stub");
if (std.mem.eql(u8, t, "pages") or std.mem.eql(u8, t, "workers")) {
const m = try rm.build(b);
const js = try wg.script(b, m, to);
if (std.mem.eql(u8, t, "workers")) {
try b.outs.add("worker.js", js, "rules", .host, "stub");
try b.outs.add("wrangler.jsonc", try std.fmt.allocPrint(a, "{{\n  \"name\": \"{s}\",\n  \"compatibility_date\": \"{s}\",\n  \"main\": \"worker.js\",\n  \"assets\": {{ \"directory\": \"../deploy\", \"binding\": \"ASSETS\", \"run_worker_first\": true }}\n}}\n", .{ if (b.site.host.project.len > 0) b.site.host.project else b.id, b.site.host.options.compatibility_date }), "rules", .host, "stub");
} else try b.outs.add("_worker.js", js, "rules", .data, "stub");
try b.outs.add("_headers", try rp.headersText(a, m), "rules", .data, "stub");
} else if (std.mem.eql(u8, t, "netlify")) {
try b.outs.add("_redirects", try std.fmt.allocPrint(a, "/* {s}/:splat 301!\n", .{to}), "rules", .data, "stub");
} else if (std.mem.eql(u8, t, "nginx")) {
try b.outs.add("nginx.conf", try std.fmt.allocPrint(a, "# website: redirect stub for {s} -> {s} (keep it at least until {s})\nserver {{\n    listen 80;\n    listen 443 ssl;\n    server_name {s} www.{s};\n    return 301 {s}$request_uri;\n}}\n", .{ b.id, to, b.site.keep_until, b.site.domain.primary, b.site.domain.primary, to }), "rules", .host, "stub");
} else if (std.mem.eql(u8, t, "apache")) {
try b.outs.add(".htaccess", try std.fmt.allocPrint(a, "# website: redirect stub for {s} -> {s} (keep it at least until {s})\n<IfModule mod_rewrite.c>\nRewriteEngine On\nRewriteRule ^(.*)$ {s}/$1 [R=301,L]\n</IfModule>\n", .{ b.id, to, b.site.keep_until, to }), "rules", .data, "stub");
} else if (std.mem.eql(u8, t, "s3")) {
const host = if (std.mem.indexOf(u8, to, "://")) |k| to[k + 3 ..] else to;
try b.outs.add("s3-hosts.json", try std.fmt.allocPrint(a, "[\n  {{ \"bucket\": \"{s}\", \"redirect_all_to_host\": \"{s}\", \"protocol\": \"https\" }}\n]\n", .{ b.site.domain.primary, host }), "rules", .host, "stub");
} else {
try b.outs.add("404.html", try rg.stubPage(a, to, true), "rules", .html, "stub");
if (std.mem.eql(u8, t, "github-pages")) try b.outs.add(".nojekyll", "", "rules", .data, "stub");
}
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
