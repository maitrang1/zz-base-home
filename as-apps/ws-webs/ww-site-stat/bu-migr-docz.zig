// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Write the MIGRATE checklist for an export
// Flo: site + target > fixed checklist steps > per-target gaps (headers, redirects, HTTPS, worker) > host files to install > Markdown text
// I/O: arena, Site, target, list of host files in the export > MIGRATE.md text
// ===================================================================
pub const std = @import("std");
pub const sc = @import("cf-site-conf.zig");
pub fn gaps(target: []const u8) []const []const u8 {
if (std.mem.eql(u8, target, "github-pages")) return &.{ "No custom headers: security headers and cache rules are lost (X-Content-Type-Options, Referrer-Policy, Permissions-Policy, CSP frame-ancestors).", "No server redirects: each exact redirect is a small page that moves the visitor on (not a real 301); splat redirects are skipped.", "Alias and www host redirects cannot be done here: point them at another host that can redirect.", "Limits: 1 GB site, about 100 GB a month of traffic (soft)." };
if (std.mem.eql(u8, target, "s3")) return &.{ "The S3 website endpoint is HTTP only: put CloudFront in front for HTTPS.", "Custom security headers need a CloudFront response-headers policy (S3 cannot send them).", "Install s3-routing-rules.json in the bucket website settings (max 50 rules); set the object redirects in s3-redirects.json; set Cache-Control and Content-Type per file from s3-meta.json." };
if (std.mem.eql(u8, target, "netlify")) return &.{ "Alias and www redirects: set them in Netlify domain settings (primary domain + domain aliases).", "_headers and _redirects are used as they are." };
if (std.mem.eql(u8, target, "nginx")) return &.{"Include nginx.conf inside your server setup and add your TLS certificate lines."};
if (std.mem.eql(u8, target, "apache")) return &.{"The .htaccess needs mod_rewrite and mod_headers, and AllowOverride All for the site folder."};
if (std.mem.eql(u8, target, "workers")) return &.{ "Workers needs the zone on Cloudflare nameservers for a custom domain.", "Deploy with wrangler from the host folder (wrangler.jsonc points at ../deploy)." };
if (std.mem.eql(u8, target, "plain")) return &.{"Content only: no headers, no redirects, no 404 rule. Set them on your server by hand."};
return &.{ "Install bulk-redirects.csv as a Cloudflare Bulk Redirect list for alias and www hosts.", "_headers and _redirects are used as they are." };
}
pub fn text(a: std.mem.Allocator, s: sc.Site, target: []const u8, host_files: []const []const u8) ![]const u8 {
var o: std.ArrayListUnmanaged(u8) = .empty;
try o.print(a, "# Moving {s} (target: {s})\n\n", .{ s.domain.primary, target });
try o.appendSlice(a, "This export holds `deploy/` (the files to upload), `host/` (host settings), `site/` (config + source to rebuild) and `site/00-urls.json` (every URL, the baseline for check-moved). It holds no secrets.\n\n## Checklist\n\n");
const steps = [_][]const u8{
"Lower the DNS TTL 1-2 days before the move; keep the old host running.",
"Remove staging `noindex` and robots blocks on the new host before it goes live.",
"Install the old-to-new 301 map (`_redirects`, `bulk-redirects.csv`, the server rules, or the redirect stub) and keep it at least 1 year.",
"Google Search Console Change of Address: only for a real domain change, for every variant (apex, www, subdomains), after the redirects are live, with both properties in one Google account. Google keeps the move about 180 days. Never use it for www/apex or for a same-URL host move. Keep the old sitemap on the old property 4-8 weeks.",
"Run `ww-site-stat check-moved <site>`: every old URL must answer one 301 hop, then 200, with the query kept. Expect 2-4 weeks of reindexing; watch 404s and indexing.",
"Email DNS (the app never touches it): publish SPF and DKIM first, then MX; lower the MX TTL to about 300 s a day or two ahead; use DMARC p=none during the move; stay under SPF's 10 DNS lookups.",
"HSTS preload removal takes time (check the current hstspreload.org rules) before a domain leaves HTTPS-only hosting.",
};
for (steps, 1..) |st, i| try o.print(a, "{d}. {s}\n", .{ i, st });
try o.appendSlice(a, "\n## What this host cannot do\n\n");
for (gaps(target)) |g| try o.print(a, "- {s}\n", .{g});
try o.appendSlice(a, "\n## Host files in this export\n\n");
if (host_files.len == 0) try o.appendSlice(a, "- none (everything is inside deploy/)\n");
for (host_files) |h| try o.print(a, "- `host/{s}`\n", .{h});
return o.toOwnedSlice(a);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
