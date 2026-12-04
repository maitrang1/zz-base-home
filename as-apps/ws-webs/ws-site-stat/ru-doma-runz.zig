// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The domain command: check, DNS plan, alias, move
// Flo: sub (check | dns-plan | add-alias | move) > site > check: preflight + DNS plan ; add-alias: free? > config ; move: dry-run plan | --live: lock > dom-move > rebuild site + stub ; --undo: dom-move.undo > rebuild
// I/O: domain check|dns-plan|add-alias|move <site> [--to host] [--undo] [--live] [--dry-run] > stdout plan / DNS records / result + summary; exit 0 | 2 usage | 3 blocked (needs --live) | 1 failed
// ===================================================================
pub const std = @import("std");
pub const ctxm = @import("ct-ctrl-ctxz.zig");
pub const out = @import("io-outp-text.zig");
pub const cl = @import("cf-conf-load.zig");
pub const sc = @import("cf-site-conf.zig");
pub const sr = @import("st-site-regi.zig");
pub const jl = @import("pa-json-load.zig");
pub const fa = @import("fs-file-atom.zig");
pub const dm = @import("ru-doma-move.zig");
pub const br = @import("bu-buil-runz.zig");
pub fn dnsLines(a: std.mem.Allocator, limits: cl.Limits, site: sc.Site, host: []const u8) ![]const []const u8 {
var lines: std.ArrayListUnmanaged([]const u8) = .empty;
const project = if (site.host.project.len > 0) site.host.project else host;
for (cl.dnsOf(limits, site.host.target)) |t| {
const x = try std.mem.replaceOwned(u8, a, t, "{host}", host);
try lines.append(a, try std.mem.replaceOwned(u8, a, x, "{project}", project));
}
return lines.items;
}
pub fn printDns(c: ctxm.Ctx, site: sc.Site, hosts: []const []const u8) void {
for (hosts) |h| {
const lines = dnsLines(c.a, c.cfg.limits, site, h) catch continue;
for (lines) |l| out.say(c.io, "dns: {s}", .{l});
}
out.say(c.io, "dns: (printed only - the app never changes DNS; mail records MX/SPF/DKIM stay as they are)", .{});
}
pub fn moveErr(c: ctxm.Ctx, e: anyerror, id: []const u8, to: []const u8) u8 {
return switch (e) {
error.BadDomain => out.fail(c.io, 2, "usage", "'{s}' is not a lowercase domain like new.example.com", .{to}),
error.SameDomain => out.fail(c.io, 2, "usage", "--to is the same domain as the site", .{}),
error.Taken => out.fail(c.io, 2, "usage", "{s} is already used in this account (a site, alias or stage)", .{to}),
error.NoSite => out.fail(c.io, 2, "usage", "no site {s}", .{id}),
error.IsStub => out.fail(c.io, 2, "usage", "{s} is a redirect stub; move the real site instead", .{id}),
error.NoUrls => out.fail(c.io, 3, "guard", "{s} has no 00-urls.json yet, so old URLs cannot be kept\nfix: ws-site-stat build --site {s}", .{ id, id }),
error.NoMove => out.fail(c.io, 2, "usage", "no domain move to undo for {s}", .{id}),
error.Busy => out.fail(c.io, 1, "down", "a site folder could not be renamed (open in another program?)", .{}),
error.BadState => out.fail(c.io, 2, "config", "00-config-site.prev.json is missing or broken: cannot undo", .{}),
else => out.fail(c.io, 1, "down", "domain: {s}", .{@errorName(e)}),
};
}
pub fn rebuild(c: ctxm.Ctx, ids: []const []const u8) u8 {
var bad: u8 = 0;
for (ids) |id| {
const r = br.buildSite(c.io, c.a, c.cfg, c.root, id, c.nowS(), .{});
if (r.ok) {
out.say(c.io, "ok: rebuilt {s} ({d} files)", .{ id, r.files });
} else {
out.err(c.io, "{s}: rebuild failed: {s}", .{ id, r.msg });
bad = r.code;
}
}
return bad;
}
pub fn run(init: std.process.Init, rest: []const []const u8) u8 {
var code: u8 = 0;
const c = ctxm.open(init, rest, .root, &code) orelse return code;
const sub = c.args.at(0) orelse return out.fail(c.io, 2, "usage", "domain needs: check | dns-plan | add-alias | move", .{});
const id = c.args.at(1) orelse c.args.get("site") orelse return out.fail(c.io, 2, "usage", "domain {s} needs a site: ws-site-stat domain {s} <site>", .{ sub, sub });
if (!sc.hostOk(id)) return out.fail(c.io, 2, "usage", "'{s}' is not a site id (a lowercase domain like shop.example.com)", .{id});
var d = jl.Diag{};
const site = sr.loadSite(c.io, c.a, c.root, id, &d) catch return out.fail(c.io, 2, "usage", "no site {s} (or its config does not load)", .{id});
const to = c.args.get("to");
if (std.mem.eql(u8, sub, "dns-plan")) {
var hosts: std.ArrayListUnmanaged([]const u8) = .empty;
if (to) |t| hosts.append(c.a, t) catch {} else {
hosts.append(c.a, site.domain.primary) catch {};
if (!std.mem.eql(u8, site.domain.www, "none")) hosts.append(c.a, std.mem.concat(c.a, u8, &.{ "www.", site.domain.primary }) catch "") catch {};
for (site.domain.aliases) |al| hosts.append(c.a, al) catch {};
}
printDns(c, site, hosts.items);
out.say(c.io, "dns-plan: {d} host names for {s} ({s})", .{ hosts.items.len, id, site.host.target });
return 0;
}
if (std.mem.eql(u8, sub, "check")) {
const t = to orelse return out.fail(c.io, 2, "usage", "domain check needs --to <new domain>", .{});
const p = dm.plan(c.io, c.a, c.root, id, t, c.nowS()) catch |e| return moveErr(c, e, id, t);
for (p.steps) |s| out.say(c.io, "plan: {s}", .{s});
printDns(c, site, &.{t});
out.say(c.io, "check: {s} -> {s} can move (keep the old domain registered until {s})", .{ id, t, p.keep_until });
return 0;
}
if (std.mem.eql(u8, sub, "add-alias")) {
const t = to orelse return out.fail(c.io, 2, "usage", "domain add-alias needs --to <alias domain>", .{});
if (!sc.hostOk(t) or std.mem.eql(u8, t, site.domain.primary)) return out.fail(c.io, 2, "usage", "'{s}' is not another lowercase domain", .{t});
if (dm.taken(c.io, c.a, c.root, t) catch |e| return out.fail(c.io, 2, "config", "cannot check if {s} is free (does the site list 00-config-sites.json load?): {s}", .{ t, @errorName(e) })) |who| return out.fail(c.io, 2, "usage", "{s} is already used by {s}", .{ t, who });
if (c.dry) {
out.say(c.io, "dry-run: {s} would get alias {s} (301 to {s}); nothing written", .{ id, t, site.domain.primary });
return 0;
}
if (!c.lock(&code)) return code;
defer c.done();
var s2 = site;
var al: std.ArrayListUnmanaged([]const u8) = .empty;
al.appendSlice(c.a, site.domain.aliases) catch return 1;
al.append(c.a, t) catch return 1;
s2.domain.aliases = al.items;
sc.validate(s2, &d) catch return out.fail(c.io, 2, "config", "the alias makes the site config invalid ({s})", .{d.key});
fa.writeAtomic(c.io, c.a, sr.cfgPath(c.a, c.root, id) catch return 1, sc.render(c.a, s2) catch return 1) catch return out.fail(c.io, 1, "down", "cannot write the site config", .{});
printDns(c, s2, &.{t});
out.say(c.io, "ok: {s} now answers {s} with a 301 to {s} (run: ws-site-stat build --site {s})", .{ id, t, site.domain.primary, id });
return 0;
}
if (std.mem.eql(u8, sub, "move")) {
if (c.args.has("undo")) {
if (!c.live) {
out.say(c.io, "dry-run: the last move of {s} would be undone (stub to the trash, folder renamed back, previous config restored); add --live", .{id});
return 0;
}
if (!c.lock(&code)) return code;
defer c.done();
const u = dm.undo(c.io, c.a, c.cfg, c.root, id, c.nowS()) catch |e| return moveErr(c, e, id, "");
const rb = rebuild(c, &.{u.old});
out.say(c.io, "ok: undone: {s} is back at {s} ({d} stub folders moved to the trash)", .{ u.new, u.old, u.trashed });
return rb;
}
const t = to orelse return out.fail(c.io, 2, "usage", "domain move needs --to <new domain> (or --undo)", .{});
if (!c.live) {
const p = dm.plan(c.io, c.a, c.root, id, t, c.nowS()) catch |e| return moveErr(c, e, id, t);
for (p.steps) |s| out.say(c.io, "plan: {s}", .{s});
printDns(c, site, &.{t});
out.say(c.io, "dry-run: nothing moved; add --live to move {s} -> {s}", .{ id, t });
return 0;
}
if (!c.lock(&code)) return code;
defer c.done();
const p = dm.move(c.io, c.a, c.root, id, t, c.nowS()) catch |e| return moveErr(c, e, id, t);
const rb = rebuild(c, &.{ t, id });
printDns(c, site, &.{t});
out.say(c.io, "next: deploy {s} and the stub {s}, then run: ws-site-stat check-moved {s}", .{ t, id, id });
out.say(c.io, "ok: moved {s} -> {s}; the stub answers the old URLs until {s}", .{ p.old, p.new, p.keep_until });
return rb;
}
return out.fail(c.io, 2, "usage", "unknown domain command '{s}' (check | dns-plan | add-alias | move)", .{sub});
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
