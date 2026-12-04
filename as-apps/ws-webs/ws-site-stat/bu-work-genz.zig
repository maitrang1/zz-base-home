// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Generate the edge worker of a site
// Flo: config JSON (langs with a home page, geo slice, cookie, base, headers, redirects, stub) > extras (source/workers/<n>/worker.js or kit/workers/<n>/worker.js, wrapped) > template markers replaced > deploy/_worker.js or host/worker.js
// I/O: Bld, rule Model, optional stub target origin > one worker script output
// ===================================================================
const std = @import("std");
const bc = @import("bu-buil-ctxz.zig");
const rm = @import("rl-rule-mode.zig");
const kd = @import("st-kitz-data.zig");
const fa = @import("fs-file-atom.zig");
const ah = @import("bu-asse-hash.zig");
const CF = .{ .cfg_mark = "/*WORKER_CONFIG*/null", .ext_mark = "/*WORKER_EXTRAS*/", .max = @as(usize, 1 << 20) };
const Red = struct { from: []const u8, to: []const u8, code: u16 };
const Conf = struct { default: []const u8, langs: []const []const u8, homes: []const []const u8, geo: std.json.ArrayHashMap([]const u8), cookie: bool, base: []const u8, headers: []const [2][]const u8, cache_assets: []const u8, redirects: []const Red, stub: ?[]const u8 };
pub fn config(b: *bc.Bld, m: rm.Model, stub: ?[]const u8) ![]const u8 {
const a = b.a;
var homes: std.ArrayListUnmanaged([]const u8) = .empty;
for (b.i18n.langs[1..]) |l| {
if (b.outs.has(try std.mem.concat(a, u8, &.{ l, "/index.html" }))) try homes.append(a, l);
}
var geo: std.json.ArrayHashMap([]const u8) = .{};
if (try kd.get(b.io, a, b.kit_dir, "i18n/geo-map.json")) |t| {
const all = try std.json.parseFromSliceLeaky(std.json.ArrayHashMap([]const u8), a, t, .{ .allocate = .alloc_always });
var it = all.map.iterator();
while (it.next()) |e| for (homes.items) |h| if (std.mem.eql(u8, h, e.value_ptr.*)) try geo.map.put(a, e.key_ptr.*, h);
}
var hdrs: std.ArrayListUnmanaged([2][]const u8) = .empty;
for (m.headers[0].headers) |h| try hdrs.append(a, .{ h.name, h.value });
var reds: std.ArrayListUnmanaged(Red) = .empty;
for (m.redirects) |r| try reds.append(a, .{ .from = r.from, .to = r.to, .code = r.code });
const c = Conf{ .default = b.site.langs.default, .langs = b.i18n.langs, .homes = if (b.site.workers.auto_lang) homes.items else &.{}, .geo = if (b.site.workers.auto_lang) geo else .{}, .cookie = b.site.workers.geo_cookie, .base = b.base, .headers = hdrs.items, .cache_assets = m.asset_cache, .redirects = reds.items, .stub = stub };
return std.json.Stringify.valueAlloc(a, c, .{});
}
fn extras(b: *bc.Bld) ![]const u8 {
const a = b.a;
var out: std.ArrayListUnmanaged(u8) = .empty;
for (b.site.workers.names) |name| {
const rel = try std.mem.concat(a, u8, &.{ "workers/", name, "/worker.js" });
const own = try fa.readOpt(b.io, a, try b.srcPath(rel), CF.max);
const code = own orelse (try kd.get(b.io, a, b.kit_dir, rel)) orelse return b.fail("workers.names: no worker '{s}' (source/workers/{s}/worker.js or kit/workers/{s}/worker.js)", .{ name, name, name });
if (std.mem.indexOf(u8, code, "function handle") == null) return b.fail("worker '{s}' must define: async function handle(request, env, ctx)", .{name});
try out.print(a, "// extra worker: {s}\nEXTRA.push((function () {{\n{s}\nreturn handle;\n}})());\n", .{ name, ah.stripBanner(code) });
}
return out.toOwnedSlice(a);
}
pub fn script(b: *bc.Bld, m: rm.Model, stub: ?[]const u8) ![]const u8 {
const a = b.a;
const tpl = (try kd.get(b.io, a, b.kit_dir, "worker/_worker.js")) orelse return b.fail("kit/worker/_worker.js is missing", .{});
const body = ah.stripBanner(tpl);
if (std.mem.indexOf(u8, body, CF.cfg_mark) == null or std.mem.indexOf(u8, body, CF.ext_mark) == null) return b.fail("kit/worker/_worker.js lost its config or extras marker", .{});
const with_cfg = try std.mem.replaceOwned(u8, a, body, CF.cfg_mark, try config(b, m, stub));
return std.mem.replaceOwned(u8, a, with_cfg, CF.ext_mark, if (stub == null) try extras(b) else "");
}
pub fn render(b: *bc.Bld, m: rm.Model) !void {
const js = try script(b, m, null);
if (std.mem.eql(u8, b.target, "workers")) {
try b.outs.add("worker.js", js, "rules", .host, "rules");
} else try b.outs.add("_worker.js", js, "rules", .data, "rules");
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
