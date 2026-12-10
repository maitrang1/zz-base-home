// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The new, on, off and list site commands
// Flo: ctx (root required) > lock for writes > site-new / registry flip / rows > text or JSON
// I/O: new <domain> [--starter blank | --from <site> [--no-posts]] [--dry-run] · on|off <site> · list > stdout lines, exit 0 ok | 2 usage | 1 busy or disk
// ===================================================================
const std = @import("std");
const ctxm = @import("ct-ctrl-ctxz.zig");
const out = @import("io-outp-text.zig");
const sc = @import("cf-site-conf.zig");
const sr = @import("st-site-regi.zig");
const sn = @import("ru-site-newz.zig");
const jl = @import("pa-json-load.zig");
const st = @import("cm-comm-stat.zig");
const CF = .{ .soon_days = @as(i64, 30) };
pub fn newCmd(init: std.process.Init, rest: []const []const u8) u8 {
var code: u8 = 0;
const c = ctxm.open(init, rest, .root, &code) orelse return code;
const domain = c.args.at(0) orelse return out.fail(c.io, 2, "usage", "new needs a domain: ww-site-stat new <domain> [--starter blank | --from <site>]", .{});
if (c.args.get("from") != null and c.args.get("starter") != null) return out.fail(c.io, 2, "usage", "--from and --starter cannot be used together", .{});
if (c.args.has("no-posts") and c.args.get("from") == null) return out.fail(c.io, 2, "usage", "--no-posts only goes with --from", .{});
if (!c.dry and !c.lock(&code)) return code;
defer c.done();
var res = sn.Result{};
sn.create(c.io, c.a, c.cfg.kit_dir, c.root, .{ .domain = domain, .starter = c.args.get("starter") orelse "blank", .from = c.args.get("from") orelse "", .no_posts = c.args.has("no-posts"), .dry = c.dry }, &res) catch |e| return switch (e) {
error.BadDomain => out.fail(c.io, 2, "usage", "'{s}' is not a lowercase domain like shop.example.com", .{domain}),
error.Exists => out.fail(c.io, 2, "usage", "site {s} already exists (sites/{s} or the site list)", .{ domain, domain }),
error.NoSource => out.fail(c.io, 2, "usage", "--from {s}: no such site", .{c.args.get("from").?}),
error.BadSource => out.fail(c.io, 2, "config", "--from {s}: its config does not load or it is a redirect stub", .{c.args.get("from").?}),
error.BadStarter => out.fail(c.io, 2, "usage", "unknown starter '{s}' (have: blank)", .{c.args.get("starter").?}),
error.UnknownField, error.ConfigValue => out.fail(c.io, 2, "config", "the site list 00-config-sites.json does not load: {s}", .{@errorName(e)}),
else => out.fail(c.io, 1, "down", "new {s} failed: {s}", .{ domain, @errorName(e) }),
};
if (c.dry) {
for (res.plan) |p| out.say(c.io, "plan: {s}", .{p});
out.say(c.io, "dry-run: new {s} would write {d} files (nothing written)", .{ domain, res.files });
return 0;
}
out.say(c.io, "ok: new site {s}, {d} files, switched off (run: ww-site-stat on {s})", .{ domain, res.files, domain });
return 0;
}
pub fn onOff(init: std.process.Init, rest: []const []const u8, on: bool) u8 {
var code: u8 = 0;
const c = ctxm.open(init, rest, .root, &code) orelse return code;
const word = if (on) "on" else "off";
const id = c.args.at(0) orelse return out.fail(c.io, 2, "usage", "{s} needs a site: ww-site-stat {s} <site>", .{ word, word });
if (!sc.hostOk(id)) return out.fail(c.io, 2, "usage", "'{s}' is not a site id (a lowercase domain like shop.example.com)", .{id});
if (c.dry) {
out.say(c.io, "dry-run: {s} would be switched {s} (nothing written)", .{ id, word });
return 0;
}
if (!c.lock(&code)) return code;
defer c.done();
const changed = sn.setEnabled(c.io, c.a, c.root, id, on) catch |e| return switch (e) {
error.NoSite => out.fail(c.io, 2, "usage", "no site {s} in the site list", .{id}),
else => out.fail(c.io, 2, "config", "the site list does not load: {s}", .{@errorName(e)}),
};
out.say(c.io, "ok: {s} is {s}{s}", .{ id, word, if (changed) "" else " (already)" });
return 0;
}
pub fn list(init: std.process.Init, rest: []const []const u8) u8 {
var code: u8 = 0;
const c = ctxm.open(init, rest, .root, &code) orelse return code;
var d = jl.Diag{};
const reg = sr.load(c.io, c.a, c.root, &d) catch {
var b: [512]u8 = undefined;
return out.fail(c.io, 2, "config", "the site list does not load: {s}", .{d.text(&b)});
};
var rows: std.ArrayListUnmanaged(st.Row) = .empty;
var warn: usize = 0;
for (reg) |r| {
const row = st.rowFor(c, r);
if (row.keep_until.len > 0 and row.days_left < CF.soon_days) warn += 1;
rows.append(c.a, row) catch return 1;
}
if (c.json) {
out.json(c.io, .{ .ok = true, .schema = 1, .app = "ww-site-stat", .cmd = "list", .exit = 0, .run_id = out.run_id, .sites = rows.items, .expiring = warn });
return 0;
}
for (rows.items) |r| {
const state = if (r.enabled) "on " else "off";
if (r.problem.len > 0) {
out.say(c.io, "{s}  {s}  problem: {s}", .{ r.id, state, r.problem });
} else if (r.keep_until.len > 0) {
out.say(c.io, "{s}  {s}  redirect -> keep until {s} ({d} days){s}", .{ r.id, state, r.keep_until, r.days_left, if (r.days_left < CF.soon_days) "  WARN: renew or let it go on purpose" else "" });
} else {
out.say(c.io, "{s}  {s}  {s}  {d} posts  {d} pages  {d} files  built {s}", .{ r.id, state, r.target, r.posts, r.pages, r.deploy_files, if (r.built) "yes" else "no" });
}
}
out.say(c.io, "ok: {d} sites, {d} stubs expiring within {d} days", .{ rows.items.len, warn, CF.soon_days });
return 0;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
