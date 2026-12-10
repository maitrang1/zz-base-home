// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The build and check commands for sites
// Flo: ctx > pick sites (a disabled site named by --site = exit 3) > lock (not for dry-run) > threads pull site ids > build-run per site in its own arena > print in site order, summary last > exit 0 | 5 partial | first failure
// I/O: --site <id>|all --jobs N --stage --core --dry-run --json > stdout per-site lines + summary; exit 0 ok | 1 failed | 2 content/config | 3 limit guard or disabled | 5 partial
// ===================================================================
const std = @import("std");
const ctxm = @import("ct-ctrl-ctxz.zig");
const out = @import("io-outp-text.zig");
const sr = @import("st-site-regi.zig");
const jl = @import("pa-json-load.zig");
const br = @import("bu-buil-runz.zig");
const sx = @import("ru-depl-secr.zig");
pub const Pick = struct { ids: []const []const u8 = &.{}, code: u8 = 0 };
pub fn pickSites(c: ctxm.Ctx, allow_off: bool) Pick {
var d = jl.Diag{};
const rows = sr.load(c.io, c.a, c.root, &d) catch {
var b: [512]u8 = undefined;
return .{ .code = out.fail(c.io, 2, "config", "the site list 00-config-sites.json does not load: {s}", .{d.text(&b)}) };
};
const want = c.args.get("site") orelse "all";
var ids: std.ArrayListUnmanaged([]const u8) = .empty;
if (std.mem.eql(u8, want, "all")) {
for (rows) |r| if (r.enabled) ids.append(c.a, r.id) catch {};
return .{ .ids = ids.items };
}
const i = sr.find(rows, want) orelse return .{ .code = out.fail(c.io, 2, "usage", "no site {s} in the site list", .{want}) };
if (!rows[i].enabled and !allow_off) return .{ .code = out.fail(c.io, 3, "disabled", "site {s} is off: nothing is built or deployed\nfix: ww-site-stat on {s}", .{ want, want }) };
ids.append(c.a, want) catch {};
return .{ .ids = ids.items };
}
const Job = struct {
c: *const ctxm.Ctx,
ids: []const []const u8,
next: std.atomic.Value(usize) = .init(0),
results: []br.Result,
opts: br.Opts,
scan: bool = false,
res_alloc: std.mem.Allocator = std.heap.page_allocator,
};
fn worker(j: *Job) void {
while (true) {
const i = j.next.fetchAdd(1, .monotonic);
if (i >= j.ids.len) return;
if (j.c.overBudget()) {
j.results[i] = .{ .id = j.ids[i], .code = 1, .class = "interrupted", .msg = "not started: run_budget_s used up (rerun to build it)" };
continue;
}
var work = std.heap.ArenaAllocator.init(std.heap.page_allocator);
defer work.deinit();
const r = br.buildSite(j.c.io, work.allocator(), j.c.cfg, j.c.root, j.ids[i], j.c.nowS(), j.opts);
const broken: []const @import("ru-site-chek.zig").Finding = if (j.scan and r.ok) @import("ru-site-chek.zig").links(work.allocator(), r.out_files, r.base) catch &.{} else &.{};
j.results[i] = r.keep(j.res_alloc, broken) catch .{ .id = j.ids[i], .code = 1, .class = "down", .msg = "out of memory while keeping the result" };
}
}
pub fn runAll(c: *const ctxm.Ctx, ids: []const []const u8, opts: br.Opts, scan: bool) ![]br.Result {
const results = try c.a.alloc(br.Result, ids.len);
var job = Job{ .c = c, .ids = ids, .results = results, .opts = opts, .scan = scan };
const n = @min(ctxm.jobs(c.*), ids.len);
var threads: std.ArrayListUnmanaged(std.Thread) = .empty;
var t: usize = 1;
while (t < n) : (t += 1) {
const th = std.Thread.spawn(.{ .stack_size = 16 << 20 }, worker, .{&job}) catch break;
try threads.append(c.a, th);
}
worker(&job);
for (threads.items) |th| th.join();
return results;
}
pub const Slim = struct { id: []const u8, ok: bool, code: u8, class: []const u8, msg: []const u8, files: usize, written: usize, same: usize, trashed: usize, kept: usize, bytes: u64, warns: []const []const u8, limits: []const @import("ru-limi-guar.zig").Line };
pub fn slim(a: std.mem.Allocator, results: []const br.Result) ![]const Slim {
const out_list = try a.alloc(Slim, results.len);
for (results, 0..) |r, i| out_list[i] = .{ .id = r.id, .ok = r.ok, .code = r.code, .class = r.class, .msg = r.msg, .files = r.files, .written = r.written, .same = r.same, .trashed = r.trashed, .kept = r.kept, .bytes = r.bytes, .warns = r.warns, .limits = r.limits };
return out_list;
}
pub fn printResults(c: ctxm.Ctx, verb: []const u8, results: []const br.Result, dry: bool) u8 {
var failed: usize = 0;
var first: u8 = 0;
var names: std.ArrayListUnmanaged([]const u8) = .empty;
for (results) |r| {
for (r.warns) |w| out.err(c.io, "warn: {s}: {s}", .{ r.id, w });
if (!r.ok) {
failed += 1;
if (first == 0) first = r.code;
names.append(c.a, r.id) catch {};
out.err(c.io, "{s}: {s}", .{ r.id, r.msg });
continue;
}
if (dry) {
out.say(c.io, "dry-run: {s}: {d} files, {d} would be written, {d} unchanged, {d} would go to the trash", .{ r.id, r.files, r.written, r.same, r.trashed });
} else out.say(c.io, "ok: {s}: {s} {d} files ({d} written, {d} unchanged, {d} kept, {d} moved to the trash)", .{ r.id, verb, r.files, r.written, r.same, r.kept, r.trashed });
}
var code: u8 = 0;
if (failed > 0) code = if (failed < results.len) 5 else first;
if (c.json) {
out.json(c.io, .{ .ok = failed == 0, .schema = 1, .app = "ww-site-stat", .cmd = verb, .exit = code, .dry_run = dry, .run_id = out.run_id, .code = if (failed == 0) "" else if (code == 5) "partial" else (results[0].class), .effects = if (dry or failed == results.len) "none" else if (failed > 0) "partial" else "done", .failed = names.items, .sites = slim(c.a, results) catch &.{} });
}
if (failed > 0) {
out.fail_code = if (code == 5) "partial" else results[0].class;
for (results) |r| if (!r.ok) {
out.fail_code = if (code == 5) "partial" else r.class;
break;
};
out.err(c.io, "{s}: {d} of {d} sites failed", .{ verb, failed, results.len });
} else out.say(c.io, "{s}: {d} sites ok{s}", .{ verb, results.len, if (dry) " (dry-run, nothing written)" else "" });
return code;
}
pub fn checkCmd(init: std.process.Init, rest: []const []const u8) u8 {
var code: u8 = 0;
const c = ctxm.open(init, rest, .root, &code) orelse return code;
const pick = pickSites(c, true);
if (pick.code != 0) return pick.code;
if (pick.ids.len == 0) {
out.say(c.io, "check: no site is on (name one with --site)", .{});
return 0;
}
const results = runAll(&c, pick.ids, .{ .stage = c.args.has("stage"), .dry = true }, true) catch return out.fail(c.io, 1, "down", "cannot start the check threads", .{});
const sk = @import("ru-site-chek.zig");
var findings: usize = 0;
var failed: usize = 0;
const Row = struct { id: []const u8, ok: bool, msg: []const u8, broken: []const sk.Finding, limits: []const @import("ru-limi-guar.zig").Line, token_set: bool, warns: []const []const u8 };
var rows: std.ArrayListUnmanaged(Row) = .empty;
for (results) |r| {
if (!r.ok) {
failed += 1;
out.err(c.io, "{s}: {s}", .{ r.id, r.msg });
rows.append(c.a, .{ .id = r.id, .ok = false, .msg = r.msg, .broken = &.{}, .limits = r.limits, .token_set = false, .warns = r.warns }) catch {};
continue;
}
const broken = r.broken;
findings += broken.len;
for (r.warns) |w| out.err(c.io, "warn: {s}: {s}", .{ r.id, w });
for (broken) |f| out.say(c.io, "{s}: broken link {s} on {s}", .{ r.id, f.link, f.page });
for (r.limits) |l| if (!std.mem.eql(u8, l.level, "ok")) out.say(c.io, "{s}: {s} {s}: {d} of {d} ({d}%)", .{ r.id, l.level, l.what, l.used, l.limit, l.pct });
var d = jl.Diag{};
var token_set = false;
if (sr.loadSite(c.io, c.a, c.root, r.id, &d)) |s| token_set = sx.secret(c, r.id, s.deploy.token_env) != null else |_| {}
out.say(c.io, "{s}: {d} files, {d} broken links, deploy token {s}", .{ r.id, r.files, broken.len, if (token_set) "set" else "not set (needed only for deploy)" });
rows.append(c.a, .{ .id = r.id, .ok = broken.len == 0, .msg = "", .broken = broken, .limits = r.limits, .token_set = token_set, .warns = r.warns }) catch {};
}
const exit: u8 = if (failed > 0) (if (failed < results.len) 5 else results[0].code) else if (findings > 0) 3 else 0;
if (c.json) out.json(c.io, .{ .ok = exit == 0, .schema = 1, .app = "ww-site-stat", .cmd = "check", .exit = exit, .run_id = out.run_id, .code = if (exit == 0) "" else if (exit == 3) "guard" else if (exit == 5) "partial" else results[0].class, .sites = rows.items });
if (exit == 3) {
out.fail_code = "guard";
out.err(c.io, "check: {d} problems found (nothing was written)", .{findings});
} else if (exit != 0) {
out.fail_code = if (exit == 5) "partial" else results[0].class;
out.err(c.io, "check: {d} of {d} sites do not build", .{ failed, results.len });
} else out.say(c.io, "check: {d} sites clean (nothing was written)", .{results.len});
return exit;
}
pub fn run(init: std.process.Init, rest: []const []const u8) u8 {
var code: u8 = 0;
const c = ctxm.open(init, rest, .root, &code) orelse return code;
if (c.args.get("target") != null) return out.fail(c.io, 2, "usage", "build uses the site's host.target; --target goes with export", .{});
const pick = pickSites(c, false);
if (pick.code != 0) return pick.code;
if (pick.ids.len == 0) {
out.say(c.io, "build: no site is on (run: ww-site-stat on <site>)", .{});
return 0;
}
if (!c.dry and !c.lock(&code)) return code;
defer c.done();
const results = runAll(&c, pick.ids, .{ .stage = c.args.has("stage"), .core = c.args.has("core"), .dry = c.dry }, false) catch return out.fail(c.io, 1, "down", "cannot start the build threads", .{});
return printResults(c, "build", results, c.dry);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
