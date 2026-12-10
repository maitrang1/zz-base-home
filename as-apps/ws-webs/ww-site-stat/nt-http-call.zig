// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One HTTP call with deadline, size cap, no redirects
// Flo: copy request > worker thread does the call > caller polls until done or deadline (abandons the worker) > status, body, Location
// I/O: io, allocator, Req{ method, url, headers, body, timeout_s } > Resp{ status, body, location } (caller frees) | HttpErro (NetFail = never left, Unsure/Timeout = may have arrived)
// ===================================================================
pub const std = @import("std");
pub const HttpErro = error{ Timeout, NetFail, Unsure, TooBig, BadReq };
pub const Req = struct {
method: std.http.Method = .GET,
url: []const u8,
headers: []const std.http.Header = &.{},
body: ?[]const u8 = null,
timeout_s: u32 = 20,
};
pub const Resp = struct {
status: u16,
body: []u8,
location: []u8,
pub fn free(self: Resp, alloc: std.mem.Allocator) void {
alloc.free(self.body);
alloc.free(self.location);
}
};
pub const ST_RUN: u8 = 0;
pub const ST_DONE: u8 = 1;
pub const ST_GONE: u8 = 2;
pub const CF = .{ .body_cap = @as(usize, 16 << 20), .poll_ms = @as(i64, 20), .max_abandoned = @as(u32, 8), .loc_max = @as(usize, 4096) };
pub const Job = struct {
io: std.Io,
method: std.http.Method,
url: []u8,
hdrs: []std.http.Header,
body: ?[]u8,
state: std.atomic.Value(u8) = .init(ST_RUN),
status: u16 = 0,
out: []u8 = &.{},
loc: []u8 = &.{},
failed: bool = false,
sent: bool = false,
too_big: bool = false,
};
pub const ga = std.heap.c_allocator;
pub const CapAlloc = struct {
cap: usize,
refused: bool = false,
fn allocator(self: *CapAlloc) std.mem.Allocator {
return .{ .ptr = self, .vtable = &.{ .alloc = alloc_, .resize = resize_, .remap = remap_, .free = free_ } };
}
fn over(self: *CapAlloc, n: usize) bool {
if (n <= self.cap) return false;
self.refused = true;
return true;
}
fn alloc_(ctx: *anyopaque, n: usize, al: std.mem.Alignment, ra: usize) ?[*]u8 {
const s: *CapAlloc = @ptrCast(@alignCast(ctx));
if (s.over(n)) return null;
return ga.rawAlloc(n, al, ra);
}
fn resize_(ctx: *anyopaque, m: []u8, al: std.mem.Alignment, n: usize, ra: usize) bool {
const s: *CapAlloc = @ptrCast(@alignCast(ctx));
if (s.over(n)) return false;
return ga.rawResize(m, al, n, ra);
}
fn remap_(ctx: *anyopaque, m: []u8, al: std.mem.Alignment, n: usize, ra: usize) ?[*]u8 {
const s: *CapAlloc = @ptrCast(@alignCast(ctx));
if (s.over(n)) return null;
return ga.rawRemap(m, al, n, ra);
}
fn free_(ctx: *anyopaque, m: []u8, al: std.mem.Alignment, ra: usize) void {
_ = ctx;
ga.rawFree(m, al, ra);
}
};
pub var g_abandoned = std.atomic.Value(u32).init(0);
pub fn jobFree(j: *Job) void {
for (j.hdrs) |h| {
ga.free(h.name);
ga.free(h.value);
}
ga.free(j.hdrs);
ga.free(j.url);
if (j.body) |b| ga.free(b);
if (j.out.len > 0) ga.free(j.out);
if (j.loc.len > 0) ga.free(j.loc);
ga.destroy(j);
}
pub fn worker(j: *Job) void {
attempt(j) catch {
j.failed = true;
};
if (j.state.cmpxchgStrong(ST_RUN, ST_DONE, .acq_rel, .acquire) != null) {
_ = g_abandoned.fetchSub(1, .acq_rel);
jobFree(j);
}
}
pub fn attempt(j: *Job) !void {
var client: std.http.Client = .{ .allocator = ga, .io = j.io };
defer client.deinit();
const uri = try std.Uri.parse(j.url);
var req = try client.request(j.method, uri, .{ .redirect_behavior = .unhandled, .extra_headers = j.hdrs, .keep_alive = false });
defer req.deinit();
if (j.body) |payload| {
req.transfer_encoding = .{ .content_length = payload.len };
var bw = try req.sendBodyUnflushed(&.{});
try bw.writer.writeAll(payload);
try bw.end();
try req.connection.?.flush();
} else try req.sendBodiless();
j.sent = true;
var resp = try req.receiveHead(&.{});
j.status = @intFromEnum(resp.head.status);
var it = resp.head.iterateHeaders();
while (it.next()) |h| {
if (std.ascii.eqlIgnoreCase(h.name, "location")) j.loc = try ga.dupe(u8, std.mem.trim(u8, h.value[0..@min(h.value.len, CF.loc_max)], " "));
}
if (j.status == 204 or j.status == 304 or j.method == .HEAD) {
req.response_content_length = 0;
req.response_transfer_encoding = .none;
return;
}
var cap = CapAlloc{ .cap = CF.body_cap };
var buf: std.Io.Writer.Allocating = .init(cap.allocator());
defer buf.deinit();
const dbuf: []u8 = switch (resp.head.content_encoding) {
.identity => &.{},
.zstd => try ga.alloc(u8, std.compress.zstd.default_window_len),
.deflate, .gzip => try ga.alloc(u8, std.compress.flate.max_window_len),
.compress => return error.UnsupportedCompressionMethod,
};
defer if (dbuf.len > 0) ga.free(dbuf);
var tbuf: [64]u8 = undefined;
var dec: std.http.Decompress = undefined;
const rd = resp.readerDecompressing(&tbuf, &dec, dbuf);
_ = rd.streamRemaining(&buf.writer) catch |e| {
if (cap.refused) j.too_big = true;
return switch (e) {
error.ReadFailed => resp.bodyErr().?,
else => e,
};
};
j.out = try ga.dupe(u8, buf.written());
}
pub fn nowMs(io: std.Io) i64 {
return std.Io.Clock.awake.now(io).toMilliseconds();
}
pub fn dupHeaders(src: []const std.http.Header) ?[]std.http.Header {
const hs = ga.alloc(std.http.Header, src.len) catch return null;
var n: usize = 0;
for (src) |h| {
const k = ga.dupe(u8, h.name) catch break;
const v = ga.dupe(u8, h.value) catch {
ga.free(k);
break;
};
hs[n] = .{ .name = k, .value = v };
n += 1;
}
if (n == src.len) return hs;
for (hs[0..n]) |h| {
ga.free(h.name);
ga.free(h.value);
}
ga.free(hs);
return null;
}
pub fn call(io: std.Io, alloc: std.mem.Allocator, req_in: Req) HttpErro!Resp {
var req = req_in;
const needs = req.method == .POST or req.method == .PUT or req.method == .PATCH;
if (needs and req.body == null) req.body = "";
if (!needs and req.body != null) return HttpErro.BadReq;
if (g_abandoned.load(.acquire) >= CF.max_abandoned) return HttpErro.NetFail;
const url = ga.dupe(u8, req.url) catch return HttpErro.NetFail;
const hs = dupHeaders(req.headers) orelse {
ga.free(url);
return HttpErro.NetFail;
};
const j = ga.create(Job) catch {
ga.free(url);
for (hs) |h| {
ga.free(h.name);
ga.free(h.value);
}
ga.free(hs);
return HttpErro.NetFail;
};
j.* = .{ .io = io, .method = req.method, .url = url, .hdrs = hs, .body = null };
if (req.body) |b| j.body = ga.dupe(u8, b) catch {
jobFree(j);
return HttpErro.NetFail;
};
const th = std.Thread.spawn(.{}, worker, .{j}) catch {
jobFree(j);
return HttpErro.NetFail;
};
th.detach();
const deadline = nowMs(io) + @as(i64, req.timeout_s) * 1000;
while (j.state.load(.acquire) == ST_RUN) {
if (nowMs(io) >= deadline) {
if (j.state.cmpxchgStrong(ST_RUN, ST_GONE, .acq_rel, .acquire) == null) {
_ = g_abandoned.fetchAdd(1, .acq_rel);
return HttpErro.Timeout;
}
break;
}
std.Io.sleep(io, .fromMilliseconds(CF.poll_ms), .awake) catch {};
}
defer jobFree(j);
if (j.too_big) return HttpErro.TooBig;
if (j.failed) return if (j.sent) HttpErro.Unsure else HttpErro.NetFail;
const body = alloc.dupe(u8, j.out) catch return HttpErro.Unsure;
const loc = alloc.dupe(u8, j.loc) catch return HttpErro.Unsure;
return .{ .status = j.status, .body = body, .location = loc };
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
