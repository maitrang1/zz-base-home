// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Loopback stand-in for the Zalo OA API
// Flo: build inputs > call > assert
// I/O: fixed inputs (tests) > pass or fail
// Run: zig build test
// ===================================================================
const std = @import("std"); const netz = std.Io.net;
pub const Mode = enum(u8) { good, reject, noise, no_token };
pub const Mock = struct { serv: netz.Server, iozz: std.Io, port: u16, thrd: std.Thread, stop: std.atomic.Value(bool) = .init(false), mode: std.atomic.Value(u8) = .init(0), tokens: std.atomic.Value(u32) = .init(0), creas: std.atomic.Value(u32) = .init(0), authed: std.atomic.Value(u32) = .init(0),
pub fn start(self: *Mock, iozz: std.Io) !void { var addr = try netz.IpAddress.parse("127.0.0.1", 0); const serv = try addr.listen(iozz, .{ .reuse_address = true }); self.* = .{ .serv = serv, .iozz = iozz, .port = serv.socket.address.getPort(), .thrd = undefined }; self.thrd = try std.Thread.spawn(.{}, loop, .{self}); }
pub fn halt(self: *Mock) void { self.stop.store(true, .release); if (netz.IpAddress.parse("127.0.0.1", self.port)) |addr| { if (addr.connect(self.iozz, .{ .mode = .stream })) |strm| strm.close(self.iozz) else |_| {} } else |_| {} self.thrd.join(); self.serv.deinit(self.iozz); }
pub fn set(self: *Mock, mode: Mode) void { self.mode.store(@backingInt(mode), .release); } };
fn loop(self: *Mock) void { while (!self.stop.load(.acquire)) { const strm = self.serv.accept(self.iozz) catch continue; defer strm.close(self.iozz); if (self.stop.load(.acquire)) return; serve(self, strm) catch {}; } }
fn reply(self: *Mock, strm: netz.Stream, body: []const u8) !void { var wbuf: [1024]u8 = undefined; var wrtr = strm.writer(self.iozz, &wbuf); try wrtr.interface.print("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {d}\r\nConnection: close\r\n\r\n{s}", .{ body.len, body }); try wrtr.interface.flush(); }
fn serve(self: *Mock, strm: netz.Stream) !void { var rbuf: [8192]u8 = undefined; var rdr = strm.reader(self.iozz, &rbuf); const inp = &rdr.interface; var path: [64]u8 = undefined; var plen: usize = 0; var clen: usize = 0; var first = true;
while (true) { const line = try inp.takeDelimiterInclusive('\n'); if (line.len <= 2) break; if (first) { var parts = std.mem.splitScalar(u8, line, ' '); _ = parts.next(); const want = parts.next() orelse "/"; plen = @min(want.len, path.len); @memcpy(path[0..plen], want[0..plen]); first = false; } else if (std.ascii.startsWithIgnoreCase(line, "content-length:")) { clen = try std.fmt.parseInt(usize, std.mem.trim(u8, line[15..], " \r\n"), 10); } else if (std.ascii.startsWithIgnoreCase(line, "access_token:") and std.mem.find(u8, line, "ACC1") != null) _ = self.authed.fetchAdd(1, .acq_rel); }
while (clen > 0) { const got = try inp.take(@min(clen, 4096)); clen -= got.len; }
const mode: Mode = @fromBackingInt(self.mode.load(.acquire)); const url = path[0..plen];
if (std.mem.eql(u8, url, "/token")) { _ = self.tokens.fetchAdd(1, .acq_rel); return reply(self, strm, if (mode == .no_token) "{\"error\":-14014}" else "{\"access_token\":\"ACC1\",\"refresh_token\":\"REF2\",\"expires_in\":\"90000\"}"); }
if (std.mem.eql(u8, url, "/crea")) { _ = self.creas.fetchAdd(1, .acq_rel); return reply(self, strm, switch (mode) { .reject => "{\"error\":-224,\"message\":\"tier\"}", .noise => "<html>", else => "{\"error\":0,\"data\":{\"token\":\"tk\"}}" }); }
return reply(self, strm, "{\"error\":0,\"data\":{\"id\":\"art9\"}}"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
