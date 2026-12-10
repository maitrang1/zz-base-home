// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build one site from source, writing only changes
// Flo: site config > Bld > assets > files > posts > pages > lists > search/feeds/sitemap/robots > rules > base path > limit guard > (dry-run ? report : write changed + trash orphans + manifest + 00-urls.json + .build-ok)
// I/O: io, arena, module Config, account root, site id, Opts > Result{ ok, exit code, counts, warnings, message }
// ===================================================================
const std = @import("std");
const cl = @import("cf-conf-load.zig");
const sc = @import("cf-site-conf.zig");
const sr = @import("st-site-regi.zig");
const jl = @import("pa-json-load.zig");
const bc = @import("bu-buil-ctxz.zig");
const fa = @import("fs-file-atom.zig");
const ah = @import("bu-asse-hash.zig");
const pb = @import("bu-post-buil.zig");
const lb = @import("bu-list-buil.zig");
const pg = @import("bu-page-buil.zig");
const ip = @import("bu-imag-proc.zig");
const ha = @import("pa-html-attr.zig");
const bm = @import("bu-buil-mani.zig");
const tm = @import("fs-tras-move.zig");
const os = @import("fs-outp-setz.zig");
const sm = @import("bu-site-maps.zig");
const fg = @import("bu-feed-genz.zig");
const sx = @import("bu-sear-inde.zig");
const rm = @import("rl-rule-mode.zig");
const lg = @import("ru-limi-guar.zig");
const hm = @import("ec-html-mini.zig");
const stb = @import("bu-stub-buil.zig");
const sk = @import("ru-site-chek.zig");
const sdb = @import("bu-side-buil.zig");
const CF = .{ .ok = ".build-ok", .wip = ".build-wip", .max = @as(usize, 64 << 20) };
pub const Opts = struct { stage: bool = false, core: bool = false, dry: bool = false, target: []const u8 = "", out_dir: []const u8 = "", urls: bool = true };
pub const Result = struct {
id: []const u8,
ok: bool = false,
code: u8 = 0,
class: []const u8 = "",
msg: []const u8 = "",
files: usize = 0,
written: usize = 0,
same: usize = 0,
trashed: usize = 0,
trash_failed: usize = 0,
kept: usize = 0,
bytes: u64 = 0,
warns: []const []const u8 = &.{},
limits: []const lg.Line = &.{},
trash_where: []const u8 = "",
out_files: []const os.OutFile = &.{},
base: []const u8 = "",
broken: []const sk.Finding = &.{},
pub fn keep(r: Result, a: std.mem.Allocator, broken: []const sk.Finding) !Result {
var x = r;
x.id = try a.dupe(u8, r.id);
x.class = try a.dupe(u8, r.class);
x.msg = try a.dupe(u8, r.msg);
x.trash_where = try a.dupe(u8, r.trash_where);
x.base = try a.dupe(u8, r.base);
const w = try a.alloc([]const u8, r.warns.len);
for (r.warns, 0..) |s, i| w[i] = try a.dupe(u8, s);
x.warns = w;
const l = try a.alloc(lg.Line, r.limits.len);
for (r.limits, 0..) |s, i| l[i] = .{ .what = try a.dupe(u8, s.what), .used = s.used, .limit = s.limit, .pct = s.pct, .level = try a.dupe(u8, s.level) };
x.limits = l;
const b = try a.alloc(sk.Finding, broken.len);
for (broken, 0..) |s, i| b[i] = .{ .page = try a.dupe(u8, s.page), .link = try a.dupe(u8, s.link) };
x.broken = b;
x.out_files = &.{};
return x;
}
};
fn oldDomains(b: *bc.Bld) ![]const []const u8 {
const a = b.a;
var out: std.ArrayListUnmanaged([]const u8) = .empty;
try out.appendSlice(a, b.site.domain.aliases);
var d = jl.Diag{};
const rows = sr.load(b.io, a, b.root, &d) catch return out.items;
for (rows) |r| {
if (std.mem.eql(u8, r.id, b.id)) continue;
const s = sr.loadSite(b.io, a, b.root, r.id, &d) catch continue;
if (s.isStub() and std.mem.eql(u8, s.redirect_to, b.site.domain.primary)) try out.append(a, r.id);
}
if (try fa.readOpt(b.io, a, try sr.sitePath(a, b.root, b.id, "00-config-site.prev.json"), 1 << 20)) |t| {
if (sc.parse(a, t, &d)) |prev| {
if (!std.mem.eql(u8, prev.domain.primary, b.site.domain.primary)) try out.append(a, prev.domain.primary);
} else |_| {}
}
return out.items;
}
fn guardOldDomains(b: *bc.Bld) !void {
const olds = try oldDomains(b);
if (olds.len == 0) return;
for (b.outs.files.items) |f| {
if (f.class != .html) continue;
const data = f.data orelse continue;
for (olds) |o| {
const needle = try std.mem.concat(b.a, u8, &.{ "//", o });
if (std.mem.indexOf(u8, data, needle)) |p| {
const after = p + needle.len;
if (after >= data.len or data[after] == '/' or data[after] == '"' or data[after] == '\'' or data[after] == ':') return b.fail("{s}: links to the old domain {s}; use {{{{site.domain}}}} or a /root/link instead", .{ f.from, o });
}
}
}
}
pub fn markerPath(a: std.mem.Allocator, root: []const u8, id: []const u8, stage: bool) ![]u8 {
return sr.sitePath(a, root, id, if (stage) ".build-ok-stage" else CF.ok);
}
fn fail(r: *Result, code: u8, class: []const u8, msg: []const u8) Result {
r.ok = false;
r.code = code;
r.class = class;
r.msg = msg;
return r.*;
}
const BaseCtx = struct { base: []const u8 };
fn baseUrl(ctx: *anyopaque, a: std.mem.Allocator, _: []const u8, _: []const u8, url: []const u8) anyerror!?[]const u8 {
const c: *BaseCtx = @ptrCast(@alignCast(ctx));
if (url.len < 1 or url[0] != '/' or (url.len > 1 and url[1] == '/')) return null;
if (std.mem.startsWith(u8, url, c.base) and (url.len == c.base.len or url[c.base.len] == '/')) return null;
return try std.mem.concat(a, u8, &.{ c.base, url });
}
fn copyFiles(b: *bc.Bld) !void {
const a = b.a;
inline for (.{ .{ "media", "media/" }, .{ "static", "" } }) |pair| {
const dir = try b.srcPath(pair[0]);
for (try fa.list(b.io, a, dir, &.{})) |f| {
if (!fa.relSafe(f.rel) and !std.mem.startsWith(u8, f.rel, ".well-known/")) return b.fail("source/{s}/{s}: file name not allowed", .{ pair[0], f.rel });
const rel = try std.mem.concat(a, u8, &.{ pair[1], f.rel });
try b.outs.addCopy(rel, try fa.under(a, dir, f.rel), f.size, "files", .media, try std.mem.concat(a, u8, &.{ "source/", pair[0], "/", f.rel }));
}
}
}
pub fn steps(b: *bc.Bld) !void {
var media = ip.Media{ .b = b };
try ah.run(b);
try copyFiles(b);
const posts = try pb.load(b);
try lb.langSets(b, posts);
try pg.scanLangs(b);
try sdb.run(b, posts);
try pb.renderAll(b, posts, &media);
try pg.run(b, &media);
try lb.run(b, posts, &media);
if (b.ignored("search")) b.skip("search") else try sx.run(b, posts);
if (b.ignored("feeds") or !b.site.seo.feeds) b.skip("feeds") else try fg.run(b, posts);
if (b.ignored("sitemap")) b.skip("sitemap") else try sm.run(b);
if (b.ignored("robots")) b.skip("robots") else try sm.robots(b);
if (b.ignored("media")) b.skip("media");
try guardOldDomains(b);
try rm.run(b);
if (b.base.len > 0) {
var bctx = BaseCtx{ .base = b.base };
for (b.outs.files.items) |*f| if (f.class == .html) {
f.data = try ha.eachUrl(b.a, f.data.?, &bctx, baseUrl);
f.size = f.data.?.len;
};
}
for (b.outs.files.items) |*f| if (f.class == .html) {
f.data = try hm.minify(b.a, f.data.?);
f.size = f.data.?.len;
};
}
fn hashOf(b: *bc.Bld, f: os.OutFile) ![64]u8 {
if (f.data) |d| return fa.sha256Hex(d);
return fa.sha256File(b.io, f.src, @as(u64, b.cfg.max_file_mib) << 20);
}
pub fn buildSite(io: std.Io, a: std.mem.Allocator, cfg: cl.Config, root: []const u8, id: []const u8, now_s: i64, o: Opts) Result {
var r = Result{ .id = id };
var d = jl.Diag{};
const site = sr.loadSite(io, a, root, id, &d) catch |e| {
var buf: [512]u8 = undefined;
if (e == error.FileNotFound) return fail(&r, 2, "config", "site config missing (sites/<id>/00-config-site.json)");
return fail(&r, 2, "config", std.fmt.allocPrint(a, "site config: {s}", .{d.text(&buf)}) catch "bad site config");
};
if (o.stage and !site.stage.enabled) return fail(&r, 2, "usage", "--stage: stage.enabled is false in the site config");
var msg: []const u8 = "";
var b = bc.init(io, a, cfg, site, root, id, .{ .stage = o.stage, .target = o.target, .core = o.core, .out_dir = o.out_dir, .dry = o.dry }, &msg) catch return fail(&r, 2, "config", if (msg.len > 0) msg else "cannot start the build");
const st = if (site.isStub()) stb.run(&b) else steps(&b);
st catch |e| {
r.warns = b.warns.items;
return switch (e) {
error.Build => fail(&r, 2, "config", b.msg),
error.OutputClash => fail(&r, 2, "config", b.outs.clash),
else => fail(&r, 1, "down", std.fmt.allocPrint(a, "build step failed: {s}", .{@errorName(e)}) catch "build failed"),
};
};
r.warns = b.warns.items;
const files = b.outs.sorted();
r.files = files.len;
for (files) |f| r.bytes += f.size;
const lim = lg.check(&b, files);
r.limits = lim.lines;
if (lim.failed) return fail(&r, 3, "guard", lim.msg);
const dir_kind: []const u8 = if (o.stage) "deploy-stage" else if (o.out_dir.len > 0) "export" else "deploy";
const old = bm.load(a, root, id, dir_kind) catch |e| return fail(&r, 1, "down", std.fmt.allocPrint(a, "cannot read the build state (.cache/{s}/state.db): {s}", .{ id, @errorName(e) }) catch "cannot read the build state");
var old_ix = bm.index(a, old) catch return fail(&r, 1, "down", "out of memory");
var rows: std.ArrayListUnmanaged(bm.Row) = .empty;
var todo: std.ArrayListUnmanaged(usize) = .empty;
for (files, 0..) |f, i| {
const h = hashOf(&b, f) catch return fail(&r, 1, "down", std.fmt.allocPrint(a, "cannot read {s}", .{f.from}) catch "cannot read a source file");
const hs = a.dupe(u8, &h) catch return fail(&r, 1, "down", "out of memory");
const host = f.class == .host;
rows.append(a, .{ .rel = f.rel, .sha = hs, .size = f.size, .step = f.step, .host = host }) catch return fail(&r, 1, "down", "out of memory");
const key = std.mem.concat(a, u8, &.{ if (host) "@" else "", f.rel }) catch return fail(&r, 1, "down", "out of memory");
const dir = if (host) b.host_dir else b.out_dir;
const dst = fa.under(a, dir, f.rel) catch return fail(&r, 1, "down", "bad path");
const same = if (old_ix.get(key)) |orow| std.mem.eql(u8, orow.sha, hs) and fa.size(io, dst) == f.size else false;
if (same) r.same += 1 else todo.append(a, i) catch return fail(&r, 1, "down", "out of memory");
_ = old_ix.remove(key);
}
var live: std.StringHashMapUnmanaged(void) = .empty;
for (files) |f| live.put(a, os.OutSet.caseKey(a, f.rel, f.class == .host) catch return fail(&r, 1, "down", "out of memory"), {}) catch return fail(&r, 1, "down", "out of memory");
var it = old_ix.iterator();
while (it.next()) |e| {
const row = e.value_ptr.*;
var keep = false;
for (b.skipped.items) |s| if (std.mem.eql(u8, s, row.step)) {
keep = true;
};
if (keep and fa.exists(io, fa.under(a, if (row.host) b.host_dir else b.out_dir, row.rel) catch continue)) {
rows.append(a, row) catch {};
live.put(a, os.OutSet.caseKey(a, row.rel, row.host) catch continue, {}) catch {};
r.kept += 1;
}
}
var orphans: std.ArrayListUnmanaged([]const u8) = .empty;
var host_orphans: std.ArrayListUnmanaged([]const u8) = .empty;
for ([_]bool{ false, true }) |host| {
const on_disk = fa.list(io, a, if (host) b.host_dir else b.out_dir, &.{".wrangler"}) catch |e| return fail(&r, 1, "down", std.fmt.allocPrint(a, "cannot list the old {s} files: {s}", .{ if (host) "host" else "deploy", @errorName(e) }) catch "cannot list old files");
for (on_disk) |f| {
const k = os.OutSet.caseKey(a, f.rel, host) catch continue;
if (!live.contains(k)) (if (host) &host_orphans else &orphans).append(a, f.rel) catch {};
}
}
r.written = todo.items.len;
r.trashed = orphans.items.len + host_orphans.items.len;
if (o.dry) {
r.out_files = files;
r.base = b.base;
r.ok = true;
return r;
}
const marker = markerPath(a, root, id, o.stage) catch return fail(&r, 1, "down", "bad path");
const wip = sr.sitePath(a, root, id, if (o.stage) CF.wip ++ "-stage" else CF.wip) catch return fail(&r, 1, "down", "bad path");
if (o.out_dir.len == 0 and fa.exists(io, marker)) std.Io.Dir.rename(std.Io.Dir.cwd(), marker, std.Io.Dir.cwd(), wip, io) catch return fail(&r, 1, "down", "cannot move the .build-ok marker aside");
for (todo.items) |i| {
const f = files[i];
const dst = fa.under(a, if (f.class == .host) b.host_dir else b.out_dir, f.rel) catch return fail(&r, 1, "down", "bad path");
if (f.data) |data| {
fa.writeAtomic(io, a, dst, data) catch |e| return fail(&r, 1, "down", std.fmt.allocPrint(a, "cannot write {s}: {s}", .{ f.rel, @errorName(e) }) catch "write failed");
} else fa.copy(io, a, f.src, dst) catch |e| return fail(&r, 1, "down", std.fmt.allocPrint(a, "cannot copy {s}: {s}", .{ f.from, @errorName(e) }) catch "copy failed");
}
if (orphans.items.len > 0) {
const m = tm.batch(io, a, cfg, root, id, b.out_dir, orphans.items, now_s);
r.trash_failed += m.failed;
r.trash_where = m.where;
}
if (host_orphans.items.len > 0) {
const m = tm.batch(io, a, cfg, root, id, b.host_dir, host_orphans.items, now_s);
r.trash_failed += m.failed;
}
for ([_]bool{ false, true }) |host| {
const base = if (host) b.host_dir else b.out_dir;
const empties = fa.emptyDirs(io, a, base, &.{".wrangler"}) catch continue;
if (empties.len == 0) continue;
r.trash_failed += tm.batch(io, a, cfg, root, id, base, empties, now_s).failed;
}
bm.save(io, a, root, id, dir_kind, rows.items) catch return fail(&r, 1, "down", "cannot save the build state (.cache/<site>/state.db)");
bm.log(io, a, root, id, .{ .ts = now_s, .run_id = @import("io-outp-text.zig").run_id, .dir = dir_kind, .files = rows.items.len, .written = r.written, .trashed = r.trashed, .ok = true, .msg = "" }) catch {};
if (!o.stage and o.out_dir.len == 0 and o.urls and !site.isStub()) {
sm.saveUrls(&b) catch return fail(&r, 1, "down", "cannot write 00-urls.json");
}
if (o.out_dir.len == 0) {
var mh: [64]u8 = undefined;
mh = fa.sha256Hex(std.json.Stringify.valueAlloc(a, rows.items, .{}) catch "");
const body = std.fmt.allocPrint(a, "{{\"files\":{d},\"manifest_sha\":\"{s}\"}}\n", .{ rows.items.len, mh }) catch "";
fa.writeAtomic(io, a, wip, body) catch return fail(&r, 1, "down", "cannot write the marker");
std.Io.Dir.rename(std.Io.Dir.cwd(), wip, std.Io.Dir.cwd(), marker, io) catch return fail(&r, 1, "down", "cannot write the .build-ok marker");
}
if (r.trash_failed > 0) b.warn("{d} old files could not be moved to the trash (still in deploy/)", .{r.trash_failed});
r.warns = b.warns.items;
r.ok = true;
return r;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
