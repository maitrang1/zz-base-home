// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Make Cloudflare and Netlify headers and redirects files
// Flo: model > _headers (rule paths, header lines) > _redirects (from to code) > host/bulk-redirects.csv (one-hop rows first) > workers: host/wrangler.jsonc + deploy/.assetsignore
// I/O: Bld, rule Model > outputs _headers, _redirects, .assetsignore; host files bulk-redirects.csv, wrangler.jsonc
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const rm = @import("rl-rule-mode.zig");
pub fn headersText(a: std.mem.Allocator, m: rm.Model) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
for (m.headers) |r| {
try out.appendSlice(a, r.path);
try out.append(a, '\n');
for (r.headers) |h| try out.print(a, "  {s}: {s}\n", .{ h.name, h.value });
}
return out.toOwnedSlice(a);
}
pub fn redirectsText(a: std.mem.Allocator, m: rm.Model) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
for (m.redirects) |r| try out.print(a, "{s} {s} {d}\n", .{ r.from, r.to, r.code });
return out.toOwnedSlice(a);
}
pub fn bulkCsv(a: std.mem.Allocator, m: rm.Model) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
try out.appendSlice(a, "source_url,target_url,status_code,preserve_query_string,include_subdomains,subpath_matching,preserve_path_suffix\n");
for (m.direct) |d| try out.print(a, "{s}{s},{s},{d},true,false,false,false\n", .{ d.host, d.path, d.to, d.code });
for (m.hosts) |h| try out.print(a, "{s}/,{s}/,{d},true,false,true,true\n", .{ h.host, h.to_origin, h.code });
return out.toOwnedSlice(a);
}
pub fn wrangler(b: *bc.Bld, worker: bool) ![]const u8 {
const a = b.a;
const name = if (b.site.host.project.len > 0) b.site.host.project else b.id;
var out: std.ArrayListUnmanaged(u8) = .empty;
try out.print(a, "{{\n  \"name\": \"{s}{s}\",\n  \"compatibility_date\": \"{s}\",\n", .{ name, if (b.stage) "-stage" else "", b.site.host.options.compatibility_date });
if (worker) try out.appendSlice(a, "  \"main\": \"worker.js\",\n");
try out.print(a, "  \"assets\": {{\n    \"directory\": \"../{s}\",\n    \"binding\": \"ASSETS\",\n    \"not_found_handling\": \"404-page\",\n    \"html_handling\": \"auto-trailing-slash\"", .{if (b.stage) "deploy-stage" else "deploy"});
if (worker) try out.appendSlice(a, ",\n    \"run_worker_first\": true");
try out.appendSlice(a, "\n  }\n}\n");
return out.toOwnedSlice(a);
}
pub fn render(b: *bc.Bld, m: rm.Model) !void {
const a = b.a;
try b.outs.add("_headers", try headersText(a, m), "rules", .data, "rules");
if (m.redirects.len > 0) try b.outs.add("_redirects", try redirectsText(a, m), "rules", .data, "rules");
const is_cf = !std.mem.eql(u8, b.target, "netlify");
if (is_cf and (m.hosts.len > 0 or m.direct.len > 0)) try b.outs.add("bulk-redirects.csv", try bulkCsv(a, m), "rules", .host, "rules");
if (std.mem.eql(u8, b.target, "workers")) {
try b.outs.add("wrangler.jsonc", try wrangler(b, rm.wantsWorker(b)), "rules", .host, "rules");
try b.outs.add(".assetsignore", "_worker.js\n.assetsignore\n", "rules", .data, "rules");
}
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
