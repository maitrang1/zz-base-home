// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Check host limits after every build, before writing
// Flo: host limit row for the target (as_of date) > measure the outputs > per limit: used / limit / percent / level > any fail = exit 3 with a fix hint
// I/O: Bld, sorted outputs > Res{ lines, failed, msg }
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const cl = @import("cf-conf-load.zig");
pub const os = @import("fs-outp-setz.zig");
pub const Line = struct { what: []const u8, used: u64, limit: u64, pct: u32, level: []const u8 };
pub const Res = struct { lines: []const Line = &.{}, failed: bool = false, msg: []const u8 = "" };
pub const HINT = "fewer languages, move big media to R2 or another host, or use Cloudflare Bulk Redirects";
pub fn add(b: *bc.Bld, lines: *std.ArrayListUnmanaged(Line), res: *Res, what: []const u8, used: u64, limit: u64) void {
if (limit == 0) return;
const pct: u32 = @intCast(@min(used * 100 / limit, 9999));
const level: []const u8 = if (used > limit) "fail" else if (pct >= b.cfg.limits.warn_pct) "warn" else "ok";
lines.append(b.a, .{ .what = what, .used = used, .limit = limit, .pct = pct, .level = level }) catch {};
if (std.mem.eql(u8, level, "fail") and !res.failed) {
res.failed = true;
res.msg = std.fmt.allocPrint(b.a, "{s} limit: {d} of {d} ({s} limits as of {s})\nfix: {s}", .{ what, used, limit, b.target, b.cfg.limits.as_of, HINT }) catch "a host limit is exceeded";
}
if (std.mem.eql(u8, level, "warn")) b.warn("{s} at {d}% of the {s} limit ({d} of {d})", .{ what, pct, b.target, used, limit });
}
pub fn check(b: *bc.Bld, files: []const os.OutFile) Res {
var res = Res{};
var lines: std.ArrayListUnmanaged(Line) = .empty;
const lim = cl.hostLimit(b.cfg.limits, b.target);
var count: u64 = 0;
var biggest: u64 = 0;
var total: u64 = 0;
var big_name: []const u8 = "";
var header_rules: u64 = 0;
var header_len: u64 = 0;
var red_static: u64 = 0;
var red_dynamic: u64 = 0;
for (files) |f| {
if (f.class == .host) continue;
count += 1;
total += f.size;
if (f.size > biggest) {
biggest = f.size;
big_name = f.rel;
}
if (std.mem.eql(u8, f.rel, "_headers")) {
var it = std.mem.splitScalar(u8, f.data orelse "", '\n');
while (it.next()) |l| {
if (l.len == 0) continue;
if (l[0] != ' ') header_rules += 1 else header_len = @max(header_len, std.mem.trim(u8, l, " ").len);
}
}
if (std.mem.eql(u8, f.rel, "_redirects")) {
var it = std.mem.splitScalar(u8, f.data orelse "", '\n');
while (it.next()) |l| {
if (l.len == 0) continue;
const from = l[0 .. std.mem.indexOfScalar(u8, l, ' ') orelse l.len];
if (std.mem.indexOfAny(u8, from, "*:") != null) red_dynamic += 1 else red_static += 1;
}
}
}
add(b, &lines, &res, "files", count, lim.files);
if (lim.file_mib > 0 and biggest > @as(u64, lim.file_mib) << 20) {
add(b, &lines, &res, std.fmt.allocPrint(b.a, "file size ({s})", .{big_name}) catch "file size", biggest, @as(u64, lim.file_mib) << 20);
} else add(b, &lines, &res, "biggest file (bytes)", biggest, @as(u64, lim.file_mib) << 20);
add(b, &lines, &res, "header rules", header_rules, lim.header_rules);
add(b, &lines, &res, "header length", header_len, lim.header_chars);
add(b, &lines, &res, "static redirects", red_static, lim.redirects_static);
add(b, &lines, &res, "dynamic redirects", red_dynamic, lim.redirects_dynamic);
add(b, &lines, &res, "site size (bytes)", total, @as(u64, lim.site_mib) << 20);
res.lines = lines.toOwnedSlice(b.a) catch &.{};
return res;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
