// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tiny loopback HTTP server for unit tests
// Flo: listen 127.0.0.1:0 > thread accepts N connections > read request (kept for asserts) > reply per rule (status, body, headers, delay, drop)
// I/O: rules list > running server (port, seen counter, last request text, every request path)
// ===================================================================
const std = @import("std");
pub const Rule = struct { status: u16 = 200, body: []const u8 = "", headers: []const u8 = "", delay_ms: u32 = 0, drop: bool = false };
const CF = .{ .req_max = 64 * 1024, .paths_max = 64, .path_len = 256 };
pub const Srv = struct {
io: std.Io,
server: std.Io.net.Server,
rules: []const Rule,
thr: ?std.Thread = null,
port: u16,
seen: std.atomic.Value(u32) = .init(0),
last_req: [CF.req_max]u8 = undefined,
last_len: usize = 0,
paths: [CF.paths_max][CF.path_len]u8 = undefined,
path_lens: [CF.paths_max]usize = undefined,
pub fn start(io: std.Io, rules: []const Rule) !*Srv {
const self = try std.heap.page_allocator.create(Srv);
errdefer std.heap.page_allocator.destroy(self);
const addr = try std.Io.net.IpAddress.parse("127.0.0.1", 0);
var server = try addr.listen(io, .{ .reuse_address = true });
errdefer server.deinit(io);
self.* = .{ .io = io, .server = server, .rules = rules, .port = server.socket.address.getPort() };
self.thr = try std.Thread.spawn(.{}, loop, .{self});
return self;
}
pub fn url(self: *Srv, buf: []u8, path: []const u8) []const u8 {
return std.fmt.bufPrint(buf, "http://127.0.0.1:{d}{s}", .{ self.port, path }) catch unreachable;
}
pub fn base(self: *Srv, buf: []u8) []const u8 {
return std.fmt.bufPrint(buf, "http://127.0.0.1:{d}", .{self.port}) catch unreachable;
}
pub fn stop(self: *Srv) void {
while (self.seen.load(.monotonic) < self.rules.len) {
const addr = std.Io.net.IpAddress.parse("127.0.0.1", self.port) catch break;
if (addr.connect(self.io, .{ .mode = .stream })) |st| st.close(self.io) else |_| break;
std.Io.sleep(self.io, .fromMilliseconds(20), .awake) catch {};
}
if (self.thr) |t| t.join();
self.server.deinit(self.io);
std.heap.page_allocator.destroy(self);
}
pub fn lastReq(self: *Srv) []const u8 {
return self.last_req[0..self.last_len];
}
pub fn pathOf(self: *Srv, i: usize) []const u8 {
if (i >= CF.paths_max or i >= self.seen.load(.monotonic)) return "";
return self.paths[i][0..self.path_lens[i]];
}
};
fn loop(self: *Srv) void {
var i: usize = 0;
while (i < self.rules.len) : (i += 1) {
var st = self.server.accept(self.io) catch return;
defer st.close(self.io);
serve(self, &st, self.rules[i], i) catch {};
_ = self.seen.fetchAdd(1, .monotonic);
}
}
fn serve(self: *Srv, st: *std.Io.net.Stream, rule: Rule, idx: usize) !void {
var rb: [16 * 1024]u8 = undefined;
var wb: [4096]u8 = undefined;
var r = st.reader(self.io, &rb);
var w = st.writer(self.io, &wb);
var clen: usize = 0;
var n: usize = 0;
var first = true;
if (idx < CF.paths_max) self.path_lens[idx] = 0;
while (true) {
const line = r.interface.takeDelimiterExclusive('\n') catch return;
r.interface.discardAll(1) catch {};
const t = std.mem.trimEnd(u8, line, "\r");
if (first and idx < CF.paths_max) {
const k = @min(t.len, CF.path_len);
@memcpy(self.paths[idx][0..k], t[0..k]);
self.path_lens[idx] = k;
}
first = false;
const take = @min(self.last_req.len - n, t.len);
@memcpy(self.last_req[n .. n + take], t[0..take]);
n += take;
if (n < self.last_req.len) {
self.last_req[n] = '\n';
n += 1;
}
if (t.len == 0) break;
if (std.ascii.startsWithIgnoreCase(t, "content-length:")) clen = std.fmt.parseInt(usize, std.mem.trim(u8, t[15..], " "), 10) catch 0;
}
var left = clen;
while (left > 0) {
var chunk: [4096]u8 = undefined;
const k = @min(left, chunk.len);
r.interface.readSliceAll(chunk[0..k]) catch break;
const take = @min(self.last_req.len - n, k);
@memcpy(self.last_req[n .. n + take], chunk[0..take]);
n += take;
left -= k;
}
self.last_len = n;
if (rule.drop) return;
if (rule.delay_ms > 0) std.Io.sleep(self.io, .fromMilliseconds(rule.delay_ms), .awake) catch {};
try w.interface.print("HTTP/1.1 {d} X\r\nContent-Type: application/json\r\n{s}Content-Length: {d}\r\nConnection: close\r\n\r\n", .{ rule.status, rule.headers, rule.body.len });
try w.interface.writeAll(rule.body);
try w.interface.flush();
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
