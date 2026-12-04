// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Console output, errors and the one JSON result line
// Flo: format into a buffer > (json wrap ? keep line : write) > finish(): one envelope {ok schema app cmd exit dry_run run_id ...}
// I/O: io, format, args > text on stdout (say) or stderr (err/note), one JSON document under --json
// ===================================================================
pub const std = @import("std");
pub const builtin = @import("builtin");
pub const CF = .{ .buf = @as(usize, 8192), .app = "ws-site-stat", .schema = @as(u32, 1) };
pub const JsonMode = enum { off, wrap };
pub var json_mode: JsonMode = .off;
pub var json_done: bool = false;
pub var fail_code: ?[]const u8 = null;
pub var quiet: bool = false;
pub var run_id: []const u8 = "000000";
pub const pa = std.heap.page_allocator;
pub var lines: std.ArrayListUnmanaged([]const u8) = .empty;
pub var err_msg: []const u8 = "";
pub var err_hint: []const u8 = "";
pub fn put(io: std.Io, f: std.Io.File, comptime fmt: []const u8, args: anytype) void {
var buf: [CF.buf]u8 = undefined;
const s = std.fmt.bufPrint(&buf, fmt ++ "\n", args) catch cut: {
var n: usize = buf.len - 1;
while (n > 0 and (buf[n] & 0xC0) == 0x80) n -= 1;
buf[n] = '\n';
break :cut buf[0 .. n + 1];
};
if (json_mode != .off) {
if (f.handle == std.Io.File.stdout().handle) return keepLine(s);
noteErr(s);
}
if (builtin.is_test) return;
f.writeStreamingAll(io, s) catch {};
}
pub fn keepLine(s: []const u8) void {
lines.append(pa, pa.dupe(u8, std.mem.trimEnd(u8, s, "\r\n")) catch return) catch {};
}
pub fn noteErr(s: []const u8) void {
var it = std.mem.splitScalar(u8, std.mem.trimEnd(u8, s, "\r\n"), '\n');
const first = it.first();
if (first.len == 0 or std.mem.startsWith(u8, first, "warn: ") or std.mem.startsWith(u8, first, "fix: ")) {
if (std.mem.startsWith(u8, first, "fix: ")) err_hint = pa.dupe(u8, first[5..]) catch "";
return;
}
err_msg = pa.dupe(u8, first) catch return;
err_hint = "";
while (it.next()) |l| if (std.mem.startsWith(u8, l, "fix: ")) {
err_hint = pa.dupe(u8, l[5..]) catch "";
};
}
pub const Class = struct { code: []const u8, retry: []const u8, effects: []const u8, hint: []const u8 };
pub const ClassRow = struct { c: []const u8, r: []const u8, e: []const u8, h: []const u8 };
pub const CLASSES = [_]ClassRow{
.{ .c = "usage", .r = "never", .e = "none", .h = "fix the call (see: ws-site-stat help)" },
.{ .c = "config", .r = "never", .e = "none", .h = "fix the config value named above" },
.{ .c = "guard", .r = "never", .e = "none", .h = "change the content or the limit named above" },
.{ .c = "disabled", .r = "never", .e = "none", .h = "turn the site on (ws-site-stat on <site>) or add --live" },
.{ .c = "conflict", .r = "never", .e = "none", .h = "same key, different content: check the ledger" },
.{ .c = "dead_session", .r = "never", .e = "none", .h = "renew the token named in the site config" },
.{ .c = "busy", .r = "later", .e = "none", .h = "another run holds this account root: wait for it to finish" },
.{ .c = "unsure", .r = "never", .e = "unknown", .h = "check the host, then settle the ledger row by hand" },
.{ .c = "partial", .r = "now", .e = "partial", .h = "rerun the failed sites listed in failed" },
.{ .c = "down", .r = "now", .e = "none", .h = "check the network or the disk, then rerun" },
.{ .c = "interrupted", .r = "now", .e = "partial", .h = "run_budget_s was used up: rerun to do the sites not started" },
};
pub fn classOf(code: u8, known: ?[]const u8) Class {
const k = known orelse switch (code) {
2 => "usage",
3 => "guard",
4 => "dead_session",
5 => "partial",
else => "down",
};
for (CLASSES) |t| if (std.mem.eql(u8, t.c, k)) return .{ .code = t.c, .retry = t.r, .effects = t.e, .hint = t.h };
return .{ .code = k, .retry = "never", .effects = "none", .hint = "" };
}
pub fn finish(io: std.Io, cmd: []const u8, code: u8, dry_run: bool) void {
if (json_mode == .off) return;
if (json_done) {
for (lines.items) |l| err(io, "{s}", .{l});
return;
}
if (code == 0) return jsonDoc(io, .{ .ok = true, .schema = CF.schema, .app = CF.app, .cmd = cmd, .exit = code, .dry_run = dry_run, .run_id = run_id, .lines = lines.items });
const k = classOf(code, fail_code);
jsonDoc(io, .{ .ok = false, .schema = CF.schema, .app = CF.app, .cmd = cmd, .code = k.code, .exit = code, .dry_run = dry_run, .msg = err_msg, .hint = if (err_hint.len > 0) err_hint else k.hint, .retry = k.retry, .effects = k.effects, .run_id = run_id, .lines = lines.items });
}
pub fn jsonDoc(io: std.Io, v: anytype) void {
const s = std.json.Stringify.valueAlloc(pa, v, .{}) catch return;
defer pa.free(s);
rawOut(io, s);
rawOut(io, "\n");
}
pub fn say(io: std.Io, comptime fmt: []const u8, args: anytype) void {
put(io, std.Io.File.stdout(), fmt, args);
}
pub fn err(io: std.Io, comptime fmt: []const u8, args: anytype) void {
put(io, std.Io.File.stderr(), fmt, args);
}
pub fn note(io: std.Io, comptime fmt: []const u8, args: anytype) void {
if (quiet) return;
put(io, std.Io.File.stderr(), fmt, args);
}
pub fn fail(io: std.Io, code: u8, class: []const u8, comptime fmt: []const u8, args: anytype) u8 {
fail_code = class;
put(io, std.Io.File.stderr(), fmt, args);
return code;
}
pub fn json(io: std.Io, v: anytype) void {
json_done = true;
jsonDoc(io, v);
}
pub fn rawOut(io: std.Io, bytes: []const u8) void {
if (builtin.is_test) return;
std.Io.File.stdout().writeStreamingAll(io, bytes) catch {};
}
pub fn utf8Cut(s: []const u8, max: usize) []const u8 {
if (s.len <= max) return s;
var n = max;
while (n > 0 and (s[n] & 0xC0) == 0x80) n -= 1;
return s[0..n];
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
