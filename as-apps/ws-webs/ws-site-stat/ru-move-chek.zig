// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Check every old URL makes one clean redirect hop
// Flo: site's 00-urls.json (old URLs) > new origin (stub redirect_to or the site itself) > per URL: GET url?cm=1 (no redirects followed) > 301/308 + Location == new + path + ?cm=1 > GET Location > 200 > findings
// I/O: check-moved <site> [--to <base URL to ask instead of the old origin>] [--max N] > stdout per-URL problems + summary; exit 0 all moved | 3 problems | 2 usage
// ===================================================================
pub const std = @import("std");
pub const ctxm = @import("ct-ctrl-ctxz.zig");
pub const out = @import("io-outp-text.zig");
pub const sc = @import("cf-site-conf.zig");
pub const sr = @import("st-site-regi.zig");
pub const jl = @import("pa-json-load.zig");
pub const sm = @import("bu-site-maps.zig");
pub const hc = @import("nt-http-call.zig");
pub const stb = @import("bu-stub-buil.zig");
pub const bc = @import("bu-buil-ctxz.zig");
pub const CF = .{ .probe = "cm=1" };
pub const Verdict = struct { ok: bool, why: []const u8 };
pub fn judge(status: u16, location: []const u8, want: []const u8, final_status: u16) Verdict {
if (status != 301 and status != 308) return .{ .ok = false, .why = if (status == 200) "answers 200 (not redirected)" else "is not a 301/308" };
if (!std.mem.eql(u8, location, want)) return .{ .ok = false, .why = "points somewhere else (or lost the path or query)" };
if (final_status == 301 or final_status == 302 or final_status == 307 or final_status == 308) return .{ .ok = false, .why = "the new URL redirects again (a chain)" };
if (final_status != 200) return .{ .ok = false, .why = "the new URL does not answer 200" };
return .{ .ok = true, .why = "" };
}
pub fn run(init: std.process.Init, rest: []const []const u8) u8 {
var code: u8 = 0;
const c = ctxm.open(init, rest, .root, &code) orelse return code;
const a = c.a;
const id = c.args.at(0) orelse c.args.get("site") orelse return out.fail(c.io, 2, "usage", "check-moved needs a site: ws-site-stat check-moved <old site>", .{});
if (!sc.hostOk(id)) return out.fail(c.io, 2, "usage", "'{s}' is not a site id (a lowercase domain like shop.example.com)", .{id});
var d = jl.Diag{};
const site = sr.loadSite(c.io, a, c.root, id, &d) catch return out.fail(c.io, 2, "usage", "no site {s} (or its config does not load)", .{id});
const urls = (sm.loadUrls(c.io, a, c.root, id) catch null) orelse return out.fail(c.io, 2, "usage", "{s} has no 00-urls.json (the old URL list)", .{id});
var msg: []const u8 = "";
var b = bc.init(c.io, a, c.cfg, site, c.root, id, .{}, &msg) catch return out.fail(c.io, 2, "config", "{s}", .{msg});
const new_origin = if (site.isStub()) (stb.newOrigin(&b) catch return 1) else (site.origin(a) catch return 1);
const ask_base = c.args.get("to");
if (urls.urls.len == 0) return out.fail(c.io, 3, "guard", "{s}: 00-urls.json lists no URLs, so nothing proves the move\nfix: restore the old site's 00-urls.json into sites/{s}/", .{ id, id });
var max: usize = urls.urls.len;
if (c.args.get("max")) |m| max = @min(max, std.fmt.parseInt(usize, m, 10) catch return out.fail(c.io, 2, "usage", "--max must be a number", .{}));
var bad: usize = 0;
for (urls.urls[0..max]) |u| {
const path = u.path;
const old_url = if (ask_base) |base| std.mem.concat(a, u8, &.{ std.mem.trimEnd(u8, base, "/"), path }) catch return 1 else u.url;
const ask = std.mem.concat(a, u8, &.{ old_url, if (std.mem.indexOfScalar(u8, old_url, '?') != null) "&" else "?", CF.probe }) catch return 1;
const want = std.mem.concat(a, u8, &.{ new_origin, path, "?", CF.probe }) catch return 1;
const r1 = hc.call(c.io, a, .{ .url = ask, .timeout_s = c.cfg.net_timeout_s }) catch |e| {
bad += 1;
out.say(c.io, "moved: {s}: cannot reach ({s})", .{ old_url, @errorName(e) });
continue;
};
var final: u16 = 0;
if (r1.status == 301 or r1.status == 308) {
const target = if (ask_base != null and std.mem.startsWith(u8, r1.location, new_origin)) std.mem.concat(a, u8, &.{ std.mem.trimEnd(u8, ask_base.?, "/"), r1.location[new_origin.len..] }) catch return 1 else r1.location;
if (hc.call(c.io, a, .{ .url = target, .timeout_s = c.cfg.net_timeout_s })) |r2| final = r2.status else |_| final = 0;
}
const v = judge(r1.status, r1.location, want, final);
if (!v.ok) {
bad += 1;
out.say(c.io, "moved: {s} {s} (got {d} -> {s})", .{ old_url, v.why, r1.status, r1.location });
}
}
if (bad > 0) return out.fail(c.io, 3, "guard", "check-moved: {d} of {d} old URLs are not moved right", .{ bad, max });
out.say(c.io, "check-moved: {d} old URLs answer one 301 hop to {s}, query kept, then 200", .{ max, new_origin });
return 0;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
