// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Smoke check right after a deploy
// Flo: base URL (smoke_base, the preview URL wrangler printed, or the site origin) > GET / > GET one post from 00-urls.json > GET a made-up path > Smoke{ ok, lines }
// I/O: io, arena, base URL, a post path (may be empty), run id, timeout > Smoke{ ok, lines[] }
// ===================================================================
pub const std = @import("std");
pub const hc = @import("nt-http-call.zig");
pub const Smoke = struct { ok: bool = true, lines: []const []const u8 = &.{} };
pub fn one(io: std.Io, a: std.mem.Allocator, url: []const u8, want: u16, timeout_s: u32, s: *Smoke, lines: *std.ArrayListUnmanaged([]const u8)) void {
const r = hc.call(io, a, .{ .url = url, .timeout_s = timeout_s }) catch |e| {
s.ok = false;
lines.append(a, std.fmt.allocPrint(a, "smoke: {s} -> {s} (wanted {d})", .{ url, @errorName(e), want }) catch "smoke: failed") catch {};
return;
};
const good = r.status == want;
if (!good) s.ok = false;
lines.append(a, std.fmt.allocPrint(a, "smoke: {s} -> {d} {s}", .{ url, r.status, if (good) "ok" else "WRONG" }) catch "") catch {};
}
pub fn run(io: std.Io, a: std.mem.Allocator, base_in: []const u8, post_path: []const u8, run_id: []const u8, timeout_s: u32) Smoke {
var s = Smoke{};
var lines: std.ArrayListUnmanaged([]const u8) = .empty;
const base = std.mem.trimEnd(u8, base_in, "/");
one(io, a, std.mem.concat(a, u8, &.{ base, "/" }) catch return s, 200, timeout_s, &s, &lines);
if (post_path.len > 0) one(io, a, std.mem.concat(a, u8, &.{ base, post_path }) catch return s, 200, timeout_s, &s, &lines);
one(io, a, std.mem.concat(a, u8, &.{ base, "/website-smoke-", run_id, "-no-such-page/" }) catch return s, 404, timeout_s, &s, &lines);
s.lines = lines.items;
return s;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
