// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Local preview server for a built site
// Flo: site + deploy folder (built?) > listen 127.0.0.1:<port or system pick> > print the URL > per connection (own thread): request line > safe path > file | dir redirect | 404.html > close ; --max N ends after N requests
// I/O: --site <id> [--stage] [--port N] [--max N] > stdout "serving <site> at http://127.0.0.1:<port>/", HTTP answers; exit 0 after --max requests or Ctrl+C
// ===================================================================
pub const std = @import("std");
pub const ctxm = @import("ct-ctrl-ctxz.zig");
pub const out = @import("io-outp-text.zig");
pub const sc = @import("cf-site-conf.zig");
pub const sr = @import("st-site-regi.zig");
pub const jl = @import("pa-json-load.zig");
pub const fa = @import("fs-file-atom.zig");
pub const rs = @import("rl-rule-buck.zig");
pub const br = @import("bu-buil-runz.zig");
pub const CF = .{ .head_max = @as(usize, 16 << 10), .file_max = @as(usize, 64 << 20), .host = "127.0.0.1" };
pub const Shared = struct { io: std.Io, root: []const u8, base: []const u8, served: std.atomic.Value(usize) = .init(0) };
pub fn pctDecode(a: std.mem.Allocator, s: []const u8) ![]const u8 {
var o: std.ArrayListUnmanaged(u8) = .empty;
var i: usize = 0;
while (i < s.len) : (i += 1) {
if (s[i] == '%' and i + 2 < s.len) {
const v = std.fmt.parseInt(u8, s[i + 1 .. i + 3], 16) catch {
try o.append(a, s[i]);
continue;
};
try o.append(a, v);
i += 2;
} else try o.append(a, s[i]);
}
return o.toOwnedSlice(a);
}
pub fn mapPath(a: std.mem.Allocator, raw: []const u8, base: []const u8) !?[]const u8 {
const q = std.mem.indexOfAny(u8, raw, "?#") orelse raw.len;
var p = try pctDecode(a, raw[0..q]);
if (p.len == 0 or p[0] != '/') return null;
if (base.len > 0) {
if (!std.mem.startsWith(u8, p, base)) return null;
p = p[base.len..];
if (p.len == 0) p = "/";
}
const rel = if (p[p.len - 1] == '/') try std.mem.concat(a, u8, &.{ p[1..], "index.html" }) else p[1..];
return if (fa.relSafe(rel)) rel else null;
}
pub fn answer(sh: *Shared, stream: std.Io.net.Stream) void {
defer stream.close(sh.io);
var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
defer arena.deinit();
const a = arena.allocator();
var rbuf: [CF.head_max]u8 = undefined;
var r = stream.reader(sh.io, &rbuf);
const line = r.interface.takeDelimiterExclusive('\n') catch return;
var parts = std.mem.tokenizeScalar(u8, std.mem.trimEnd(u8, line, "\r"), ' ');
const method = parts.next() orelse return;
const target = parts.next() orelse return;
const head_only = std.mem.eql(u8, method, "HEAD");
var status: []const u8 = "200 OK";
var body: []const u8 = "";
var ctype: []const u8 = "text/plain; charset=utf-8";
var location: []const u8 = "";
if (!std.mem.eql(u8, method, "GET") and !head_only) {
status = "405 Method Not Allowed";
body = "only GET and HEAD\n";
} else if (mapPath(a, target, sh.base) catch null) |rel| {
const full = fa.under(a, sh.root, rel) catch return;
if (fa.isDir(sh.io, full)) {
status = "301 Moved Permanently";
location = std.mem.concat(a, u8, &.{ std.mem.trimEnd(u8, target, "/"), "/" }) catch return;
} else if (fa.read(sh.io, a, full, CF.file_max)) |data| {
body = data;
ctype = rs.contentType(rel);
} else |_| {
status = "404 Not Found";
ctype = "text/html; charset=utf-8";
body = fa.read(sh.io, a, fa.under(a, sh.root, "404.html") catch return, CF.file_max) catch "not found\n";
}
} else {
status = "400 Bad Request";
body = "bad path\n";
}
var wbuf: [4096]u8 = undefined;
var w = stream.writer(sh.io, &wbuf);
w.interface.print("HTTP/1.1 {s}\r\nContent-Type: {s}\r\nContent-Length: {d}\r\nCache-Control: no-store\r\nConnection: close\r\n", .{ status, ctype, body.len }) catch return;
if (location.len > 0) w.interface.print("Location: {s}\r\n", .{location}) catch return;
w.interface.writeAll("\r\n") catch return;
if (!head_only) w.interface.writeAll(body) catch return;
w.interface.flush() catch return;
_ = sh.served.fetchAdd(1, .monotonic);
}
pub fn run(init: std.process.Init, rest: []const []const u8) u8 {
var code: u8 = 0;
const c = ctxm.open(init, rest, .root, &code) orelse return code;
const id = c.args.get("site") orelse return out.fail(c.io, 2, "usage", "serve needs --site <id>", .{});
if (!sc.hostOk(id)) return out.fail(c.io, 2, "usage", "'{s}' is not a site id (a lowercase domain like shop.example.com)", .{id});
var d = jl.Diag{};
const site = sr.loadSite(c.io, c.a, c.root, id, &d) catch return out.fail(c.io, 2, "usage", "no site {s} (or its config does not load)", .{id});
const stage = c.args.has("stage");
const dir = sr.sitePath(c.a, c.root, id, if (stage) "deploy-stage" else "deploy") catch return 1;
const marker = br.markerPath(c.a, c.root, id, stage) catch return 1;
if (!fa.exists(c.io, marker)) return out.fail(c.io, 3, "guard", "{s} has no finished build to show\nfix: ww-site-stat build --site {s}{s}", .{ id, id, if (stage) " --stage" else "" });
var port: u16 = c.cfg.serve_port;
if (c.args.get("port")) |p| port = std.fmt.parseInt(u16, p, 10) catch return out.fail(c.io, 2, "usage", "--port must be 0-65535, got '{s}'", .{p});
var max: usize = 0;
if (c.args.get("max")) |m| max = std.fmt.parseInt(usize, m, 10) catch return out.fail(c.io, 2, "usage", "--max must be a number of requests, got '{s}'", .{m});
const addr = std.Io.net.IpAddress.parse(CF.host, port) catch return out.fail(c.io, 2, "usage", "bad port {d}", .{port});
if (port != 0) {
const probe = addr.connect(c.io, .{ .mode = .stream });
if (probe) |st| {
st.close(c.io);
return out.fail(c.io, 1, "down", "port {d} is already in use on {s} (is another `ww-site-stat serve` running?)\nfix: stop it, or pass --port <other> (0 = the system picks)", .{ port, CF.host });
} else |_| {}
}
var server = addr.listen(c.io, .{ .reuse_address = true }) catch return out.fail(c.io, 1, "down", "cannot listen on {s}:{d} (another program may use that port)\nfix: stop the other program, or pass --port <other> (0 = the system picks)", .{ CF.host, port });
defer server.deinit(c.io);
const real_port = server.socket.address.getPort();
var sh = Shared{ .io = c.io, .root = dir, .base = std.mem.trimEnd(u8, site.host.base_path, "/") };
out.say(c.io, "serving {s} at http://{s}:{d}{s}/ (Ctrl+C to stop)", .{ id, CF.host, real_port, sh.base });
var accepted: usize = 0;
while (max == 0 or accepted < max) {
const stream = server.accept(c.io) catch |e| switch (e) {
error.SocketNotListening, error.Canceled => break,
else => continue,
};
accepted += 1;
if (max > 0 and accepted >= max) {
answer(&sh, stream);
break;
}
const th = std.Thread.spawn(.{ .stack_size = 1 << 20 }, answer, .{ &sh, stream }) catch {
answer(&sh, stream);
continue;
};
th.detach();
}
out.say(c.io, "serve: {d} requests answered", .{sh.served.load(.monotonic)});
return 0;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
