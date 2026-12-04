// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Deploy a built site to Cloudflare with wrangler
// Flo: site (pages/workers, .build-ok) > token (env var NAME, else <secrets_dir>/<site>.env, default ~/.zz-base-home-secr/as-apps/ws-webs/ws-site-stat) > key = sha(build + project + branch) > ledger: done ? replay : pending ? unsure (stop) > dry-run ? plan : pending row > git push (optional) > wrangler > done|failed|unsure > smoke test
// I/O: deploy [--site <id>|all] [--stage] [--live [--prod]] [--yes] [--secrets path] · setup <site> [--live] > stdout plan / result line (smoke n/n); failed smoke checks listed; summary only for 2+ sites; exit 0 | 1 failed or unsure | 2 usage | 3 not built | 4 token missing | 5 partial (smoke failed)
// ===================================================================
pub const std = @import("std");
pub const ctxm = @import("ct-ctrl-ctxz.zig");
pub const out = @import("io-outp-text.zig");
pub const sc = @import("cf-site-conf.zig");
pub const sr = @import("st-site-regi.zig");
pub const jl = @import("pa-json-load.zig");
pub const fa = @import("fs-file-atom.zig");
pub const ds = @import("db-site-stor.zig");
pub const er = @import("pc-exec-runz.zig");
pub const br = @import("bu-buil-runz.zig");
pub const sm = @import("bu-site-maps.zig");
pub const cb = @import("cm-comm-buil.zig");
pub const smk = @import("ru-depl-smok.zig");
pub const CF = .{ .git_timeout_s = @as(u32, 300), .setup_timeout_s = @as(u32, 120), .token_var = "CLOUDFLARE_API_TOKEN", .account_var = "CLOUDFLARE_ACCOUNT_ID" };
pub fn fromFile(a: std.mem.Allocator, text: []const u8, name: []const u8) ?[]const u8 {
var it = std.mem.splitScalar(u8, text, '\n');
while (it.next()) |raw| {
const l = std.mem.trim(u8, raw, " \t\r");
if (l.len == 0 or l[0] == '#') continue;
const eq = std.mem.indexOfScalar(u8, l, '=') orelse continue;
if (!std.mem.eql(u8, std.mem.trim(u8, l[0..eq], " "), name)) continue;
const v = std.mem.trim(u8, l[eq + 1 ..], " \"'");
return a.dupe(u8, v) catch null;
}
return null;
}
pub fn secrDir(a: std.mem.Allocator, raw: []const u8, home: ?[]const u8) ?[]const u8 {
if (!std.mem.eql(u8, raw, "~") and !std.mem.startsWith(u8, raw, "~/") and !std.mem.startsWith(u8, raw, "~\\")) return raw;
const h = home orelse return null;
if (h.len == 0) return null;
return if (raw.len == 1) h else std.fs.path.join(a, &.{ h, raw[2..] }) catch null;
}
pub fn secrHome(c: ctxm.Ctx) ?[]const u8 {
return if (@import("builtin").os.tag == .windows) c.envGet("USERPROFILE") orelse c.envGet("HOME") else c.envGet("HOME");
}
pub fn secrPath(c: ctxm.Ctx) []const u8 {
return c.args.get("secrets") orelse secrDir(c.a, c.cfg.secrets_dir, secrHome(c)) orelse c.cfg.secrets_dir;
}
pub fn secret(c: ctxm.Ctx, id: []const u8, name: []const u8) ?[]const u8 {
if (c.envGet(name)) |v| if (v.len > 0) return v;
const sp = c.args.get("secrets") orelse secrDir(c.a, c.cfg.secrets_dir, secrHome(c)) orelse return null;
const file = if (fa.isDir(c.io, sp)) (std.fs.path.join(c.a, &.{ sp, std.mem.concat(c.a, u8, &.{ id, ".env" }) catch return null }) catch return null) else sp;
const text = (fa.readOpt(c.io, c.a, file, 64 << 10) catch return null) orelse return null;
return fromFile(c.a, text, name);
}
pub fn urlIn(text: []const u8) []const u8 {
var best: []const u8 = "";
var i: usize = 0;
while (std.mem.indexOfPos(u8, text, i, "https://")) |p| {
var e = p;
while (e < text.len and !std.ascii.isWhitespace(text[e]) and text[e] != '"' and text[e] != '\'' and text[e] != ')') e += 1;
const u = std.mem.trimEnd(u8, text[p..e], ".,");
if (std.mem.indexOf(u8, u, ".pages.dev") != null or std.mem.indexOf(u8, u, ".workers.dev") != null) return u;
if (best.len == 0) best = u;
i = e;
}
return best;
}
pub const Ledger = struct { state: []const u8 = "", url: []const u8 = "" };
pub fn ledgerGet(a: std.mem.Allocator, root: []const u8, id: []const u8, key: []const u8) !Ledger {
const db = (try ds.peekSite(a, root, id)) orelse return .{};
defer db.close();
const st = try db.prep("SELECT state, url FROM deploy_log WHERE idem=?1");
defer st.done();
st.text(1, key);
if (!try st.step()) return .{};
return .{ .state = try st.colDup(a, 0), .url = try st.colDup(a, 1) };
}
pub fn ledgerSet(c: ctxm.Ctx, id: []const u8, key: []const u8, target: []const u8, branch: []const u8, prod: bool, state: []const u8, url: []const u8, note: []const u8) !void {
const db = try ds.openSite(c.io, c.a, c.root, id);
defer db.close();
const st = try db.prep("INSERT INTO deploy_log(idem, ts, run_id, target, branch, prod, state, url, note) VALUES(?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9) ON CONFLICT(idem) DO UPDATE SET ts=excluded.ts, run_id=excluded.run_id, state=excluded.state, url=excluded.url, note=excluded.note");
defer st.done();
st.text(1, key);
st.int(2, c.nowS());
st.text(3, out.run_id);
st.text(4, target);
st.text(5, branch);
st.int(6, @intFromBool(prod));
st.text(7, state);
st.text(8, url);
st.text(9, note);
_ = try st.step();
}
pub fn childEnv(c: ctxm.Ctx, token: []const u8, account: ?[]const u8) !std.process.Environ.Map {
var m = try c.env.clone(c.a);
try m.put(CF.token_var, token);
if (account) |acc| try m.put(CF.account_var, acc);
return m;
}
pub const Outcome = struct { id: []const u8, code: u8 = 0, class: []const u8 = "", msg: []const u8 = "", url: []const u8 = "", replayed: bool = false, smoke: []const []const u8 = &.{}, key: []const u8 = "", shown: []const u8 = "" };
pub fn internal(o: Outcome) Outcome {
var x = o;
x.code = 1;
x.class = "down";
x.msg = "internal error (out of memory or a bad path): nothing more was sent";
return x;
}
pub fn deployOne(c: ctxm.Ctx, id: []const u8) Outcome {
const a = c.a;
var o = Outcome{ .id = id };
var d = jl.Diag{};
const site = sr.loadSite(c.io, a, c.root, id, &d) catch {
o.code = 2;
o.class = "config";
o.msg = "site config does not load";
return o;
};
const t = site.host.target;
const pages = std.mem.eql(u8, t, "pages");
if (!pages and !std.mem.eql(u8, t, "workers")) {
o.code = 2;
o.class = "usage";
o.msg = std.fmt.allocPrint(a, "deploy works for pages and workers; {s} sites: ws-site-stat export {s} --target {s}, then upload", .{ t, id, t }) catch "";
return o;
}
const stage = c.args.has("stage");
const marker = br.markerPath(a, c.root, id, stage) catch return internal(o);
const mark = (fa.readOpt(c.io, a, marker, 4096) catch null) orelse {
o.code = 3;
o.class = "guard";
o.msg = std.fmt.allocPrint(a, "no finished build (no .build-ok){s}\nfix: ws-site-stat build --site {s}", .{ if (stage) " for the stage" else "", id }) catch "";
return o;
};
const base_project = if (site.host.project.len > 0) site.host.project else id;
const project = if (stage and !pages) std.mem.concat(a, u8, &.{ base_project, "-stage" }) catch return internal(o) else base_project;
const branch = if (c.prod) site.deploy.prod_branch else site.deploy.preview_branch;
const dir = sr.sitePath(a, c.root, id, if (stage) "deploy-stage" else "deploy") catch return internal(o);
const host = sr.sitePath(a, c.root, id, if (stage) "host-stage" else "host") catch return internal(o);
const key_src = std.mem.concat(a, u8, &.{ mark, "|", t, "|", project, "|", branch }) catch return internal(o);
const key_h = fa.sha256Hex(key_src);
o.key = a.dupe(u8, key_h[0..32]) catch "";
var argv: std.ArrayListUnmanaged([]const u8) = .empty;
argv.append(a, c.cfg.wrangler_path) catch return internal(o);
if (pages) {
argv.appendSlice(a, &.{ "pages", "deploy", dir, "--project-name", project, "--branch", branch, "--commit-dirty=true" }) catch return internal(o);
} else {
const wcfg = std.fs.path.join(a, &.{ host, "wrangler.jsonc" }) catch return internal(o);
const verb: []const []const u8 = if (c.prod or stage) &.{"deploy"} else &.{ "versions", "upload" };
argv.appendSlice(a, verb) catch return internal(o);
argv.appendSlice(a, &.{ "--config", wcfg }) catch return internal(o);
}
const led = ledgerGet(a, c.root, id, o.key) catch Ledger{};
if (std.mem.eql(u8, led.state, "done")) {
o.replayed = true;
o.url = led.url;
o.msg = "same build, project and branch already deployed: nothing sent again";
return o;
}
if ((std.mem.eql(u8, led.state, "pending") or std.mem.eql(u8, led.state, "unsure")) and !c.yes) {
o.code = 1;
o.class = "unsure";
o.msg = std.fmt.allocPrint(a, "an earlier deploy of this exact build did not finish clearly ({s})\nfix: look at the {s} dashboard; to send it again anyway add --yes", .{ led.state, if (pages) "Pages" else "Workers" }) catch "";
return o;
}
if (!c.live) {
var line: std.ArrayListUnmanaged(u8) = .empty;
for (argv.items, 0..) |w, i| {
if (i > 0) line.append(a, ' ') catch {};
line.appendSlice(a, w) catch {};
}
out.say(c.io, "plan: {s}: {s} (token from env {s}, branch {s}{s})", .{ id, line.items, site.deploy.token_env, branch, if (c.prod) ", production" else ", preview" });
o.msg = "dry-run";
return o;
}
const token = secret(c, id, site.deploy.token_env) orelse {
o.code = 4;
o.class = "dead_session";
o.msg = std.fmt.allocPrint(a, "no Cloudflare token: set env var {s} or put {s}=<token> in {s}{c}{s}.env", .{ site.deploy.token_env, site.deploy.token_env, secrPath(c), std.fs.path.sep, id }) catch "";
return o;
};
const account = secret(c, id, site.deploy.account_env);
ledgerSet(c, id, o.key, t, branch, c.prod, "pending", "", "") catch {
o.code = 1;
o.class = "down";
o.msg = "cannot write the deploy ledger (.cache/<site>/state.db)";
return o;
};
if (site.deploy.git_push) {
const site_rel = std.mem.concat(a, u8, &.{ "sites/", id }) catch return internal(o);
const msg = std.fmt.allocPrint(a, "ws-site-stat deploy {s} {s}", .{ id, out.run_id }) catch return internal(o);
_ = er.run(c.io, a, &.{ "git", "-C", c.root, "add", "--", site_rel }, CF.git_timeout_s, null, "");
const cm = er.run(c.io, a, &.{ "git", "-C", c.root, "commit", "-m", msg, "--", site_rel }, CF.git_timeout_s, null, "");
const nothing = std.mem.indexOf(u8, cm.out, "nothing to commit") != null or std.mem.indexOf(u8, cm.out, "nothing added") != null;
const push = if (cm.code == 0 or nothing) er.run(c.io, a, &.{ "git", "-C", c.root, "push" }, CF.git_timeout_s, null, "") else cm;
if (!push.started or push.code != 0) {
ledgerSet(c, id, o.key, t, branch, c.prod, "failed", "", "git push failed") catch {};
o.code = 1;
o.class = "down";
o.msg = std.fmt.allocPrint(a, "git push failed before the deploy (nothing uploaded): {s}", .{std.mem.trim(u8, push.err, " \r\n")}) catch "";
return o;
}
}
var env = childEnv(c, token, account) catch return internal(o);
const r = er.run(c.io, a, argv.items, site.deploy.timeout_s, &env, "");
if (r.missing) {
ledgerSet(c, id, o.key, t, branch, c.prod, "failed", "", "wrangler not found") catch {};
o.code = 1;
o.class = "down";
o.msg = std.fmt.allocPrint(a, "wrangler not found ({s})\nfix: install it (npm i -g wrangler) or set wrangler_path in aa-conf-main.json", .{c.cfg.wrangler_path}) catch "";
return o;
}
if (r.timed_out or r.unsure) {
ledgerSet(c, id, o.key, t, branch, c.prod, "unsure", "", if (r.timed_out) "timed out" else r.err) catch {};
o.code = 1;
o.class = "unsure";
o.msg = std.fmt.allocPrint(a, "wrangler {s}: the upload may or may not have gone out\nfix: look at the dashboard, then rerun with --yes only if it did not", .{if (r.timed_out) "did not finish in time" else "ended unclearly (killed, or too much output)"}) catch "";
return o;
}
if (r.code != 0) {
ledgerSet(c, id, o.key, t, branch, c.prod, "failed", "", std.mem.trim(u8, r.err, " \r\n")) catch {};
const auth = std.mem.indexOf(u8, r.err, "Authentication") != null or std.mem.indexOf(u8, r.err, "10000") != null;
o.code = if (auth) 4 else 1;
o.class = if (auth) "dead_session" else "down";
o.msg = std.fmt.allocPrint(a, "wrangler failed (exit {d}): {s}", .{ r.code, out.utf8Cut(std.mem.trim(u8, r.err, " \r\n"), 400) }) catch "";
return o;
}
o.url = urlIn(r.out);
ledgerSet(c, id, o.key, t, branch, c.prod, "done", o.url, "") catch out.err(c.io, "warn: {s}: deployed, but the ledger row was not saved: the next run will stop and ask for --yes", .{id});
const base = if (site.deploy.smoke_base.len > 0) site.deploy.smoke_base else if (c.prod or o.url.len == 0) (site.origin(a) catch "") else o.url;
o.shown = if (c.prod and base.len > 0) base else o.url;
var post: []const u8 = "";
if (sm.loadUrls(c.io, a, c.root, id) catch null) |uf| for (uf.urls) |u| if (std.mem.eql(u8, u.kind, "post")) {
post = u.path;
break;
};
const s = smk.run(c.io, a, base, post, out.run_id, c.cfg.net_timeout_s);
o.smoke = s.lines;
if (!s.ok) {
o.code = 5;
o.class = "partial";
o.msg = if (c.prod) std.fmt.allocPrint(a, "deployed, but the smoke test failed\nfix: roll back with: cloudflare.exe pages rollback --project {s}", .{project}) catch "" else "deployed to the preview, but the smoke test failed";
}
return o;
}
pub const zcmdz1 = @import("ru-depl-cmdz.zig");
pub const deployCmd = zcmdz1.deployCmd;
pub const setupCmd = zcmdz1.setupCmd;
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
