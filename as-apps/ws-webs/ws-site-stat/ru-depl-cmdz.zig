// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The deploy and setup commands
// Flo: site (pages/workers, .build-ok) > token (env var NAME, else <secrets_dir>/<site>.env, default ~/.zz-base-home-secr/as-apps/ws-webs/ws-site-stat) > key = sha(build + project + branch) > ledger: done ? replay : pending ? unsure (stop) > dry-run ? plan : pending row > git push (optional) > wrangler > done|failed|unsure > smoke test
// I/O: deploy [--site <id>|all] [--stage] [--live [--prod]] [--yes] [--secrets path] · setup <site> [--live] > stdout plan / result line (smoke n/n); failed smoke checks listed; summary only for 2+ sites; exit 0 | 1 failed or unsure | 2 usage | 3 not built | 4 token missing | 5 partial (smoke failed)
// ===================================================================
pub const std = @import("std");
pub const ctxm = @import("ct-ctrl-ctxz.zig");
pub const out = @import("io-outp-text.zig");
pub const sc = @import("cf-site-conf.zig");
pub const sr = @import("st-site-regi.zig");
pub const jl = @import("pa-json-load.zig");
pub const er = @import("pc-exec-runz.zig");
pub const cb = @import("cm-comm-buil.zig");
const zhome = @import("ru-depl-runz.zig");
const CF = zhome.CF;
const secret = zhome.secret;
const childEnv = zhome.childEnv;
const Outcome = zhome.Outcome;
const deployOne = zhome.deployOne;
pub fn deployCmd(init: std.process.Init, rest: []const []const u8) u8 {
var code: u8 = 0;
const c = ctxm.open(init, rest, .root, &code) orelse return code;
const pick = cb.pickSites(c, false);
if (pick.code != 0) return pick.code;
if (pick.ids.len == 0) {
out.say(c.io, "deploy: no site is on", .{});
return 0;
}
if (c.live and !c.lock(&code)) return code;
defer c.done();
var results: std.ArrayListUnmanaged(Outcome) = .empty;
var failed: usize = 0;
var first: u8 = 0;
var first_class: []const u8 = "";
for (pick.ids) |id| {
const o = if (c.overBudget()) Outcome{ .id = id, .code = 1, .class = "interrupted", .msg = "not started: run_budget_s used up (rerun to deploy it)" } else deployOne(c, id);
results.append(c.a, o) catch {};
for (o.smoke) |l| if (!std.mem.endsWith(u8, l, " ok")) out.say(c.io, "{s}: {s}", .{ id, l });
if (o.code != 0) {
failed += 1;
if (first == 0) {
first = o.code;
first_class = o.class;
}
out.err(c.io, "{s}: {s}", .{ id, o.msg });
} else if (o.replayed) {
out.say(c.io, "ok: {s}: replayed ({s}) {s}", .{ id, o.msg, o.url });
} else if (c.live) out.say(c.io, "ok: {s}: deployed {s} (smoke {d}/{d})", .{ id, if (o.shown.len > 0) o.shown else o.url, o.smoke.len, o.smoke.len });
}
const exit: u8 = if (failed == 0) 0 else if (failed < results.items.len) 5 else first;
if (c.json) out.json(c.io, .{ .ok = failed == 0, .schema = 1, .app = "ws-site-stat", .cmd = "deploy", .exit = exit, .dry_run = !c.live, .run_id = out.run_id, .code = if (exit == 0) "" else if (exit == 5 and results.items.len > 1) "partial" else first_class, .effects = if (!c.live) "none" else if (failed == 0) "done" else "unknown", .sites = results.items });
if (exit != 0) {
out.fail_code = if (exit == 5 and results.items.len > 1) "partial" else first_class;
out.err(c.io, "deploy: {d} of {d} sites did not deploy cleanly", .{ failed, results.items.len });
} else if (!c.live) {
out.say(c.io, "dry-run: {d} sites planned, nothing uploaded (add --live; production needs --live --prod)", .{results.items.len});
} else if (results.items.len > 1) out.say(c.io, "deploy: {d} sites ok", .{results.items.len});
return exit;
}
pub fn setupCmd(init: std.process.Init, rest: []const []const u8) u8 {
var code: u8 = 0;
const c = ctxm.open(init, rest, .root, &code) orelse return code;
const a = c.a;
const id = c.args.at(0) orelse c.args.get("site") orelse return out.fail(c.io, 2, "usage", "setup needs a site: ws-site-stat setup <site>", .{});
if (!sc.hostOk(id)) return out.fail(c.io, 2, "usage", "'{s}' is not a site id (a lowercase domain like shop.example.com)", .{id});
var d = jl.Diag{};
const site = sr.loadSite(c.io, a, c.root, id, &d) catch return out.fail(c.io, 2, "usage", "no site {s} (or its config does not load)", .{id});
const project = if (site.host.project.len > 0) site.host.project else id;
if (std.mem.eql(u8, site.host.target, "pages")) {
out.say(c.io, "step 1: {s} pages project create {s} --production-branch {s}", .{ c.cfg.wrangler_path, project, site.deploy.prod_branch });
out.say(c.io, "step 2 (dashboard): Workers & Pages > {s} > Custom domains > Set up a domain: {s}", .{ project, site.domain.primary });
if (!std.mem.eql(u8, site.domain.www, "none")) out.say(c.io, "step 2b (dashboard): also add www.{s} (it redirects to the canonical host)", .{site.domain.primary});
} else if (std.mem.eql(u8, site.host.target, "workers")) {
out.say(c.io, "step 1: nothing to create: the first deploy creates the Worker {s}", .{project});
out.say(c.io, "step 2 (dashboard): Workers & Pages > {s} > Settings > Domains & Routes > Add custom domain: {s}", .{ project, site.domain.primary });
return 0;
} else return out.fail(c.io, 2, "usage", "setup is for pages and workers sites; {s} sites are set up on their own host (see MIGRATE.md of an export)", .{site.host.target});
if (!c.live) {
out.say(c.io, "dry-run: nothing created (add --live to run step 1)", .{});
return 0;
}
const token = secret(c, id, site.deploy.token_env) orelse return out.fail(c.io, 4, "dead_session", "no Cloudflare token: set env var {s} or put {s}=<token> in {s}{c}{s}.env", .{ site.deploy.token_env, site.deploy.token_env, zhome.secrPath(c), std.fs.path.sep, id });
var env = childEnv(c, token, secret(c, id, site.deploy.account_env)) catch return 1;
const r = er.run(c.io, a, &.{ c.cfg.wrangler_path, "pages", "project", "create", project, "--production-branch", site.deploy.prod_branch }, CF.setup_timeout_s, &env, "");
if (r.missing) return out.fail(c.io, 1, "down", "wrangler not found ({s})", .{c.cfg.wrangler_path});
if (r.code != 0) {
if (std.mem.indexOf(u8, r.err, "already exists") != null or std.mem.indexOf(u8, r.out, "already exists") != null) {
out.say(c.io, "ok: project {s} already exists", .{project});
return 0;
}
return out.fail(c.io, 1, "down", "wrangler failed (exit {d}): {s}", .{ r.code, out.utf8Cut(std.mem.trim(u8, r.err, " \r\n"), 400) });
}
out.say(c.io, "ok: project {s} created; do step 2 in the dashboard", .{project});
return 0;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
