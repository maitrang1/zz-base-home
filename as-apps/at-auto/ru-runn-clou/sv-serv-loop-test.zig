// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for sv-serv-loop.zig (real loopback server on a spare port, fake token)
// Flo: start server in a thread > ping > auth (none, wrong, right) > unknown job > dedupe > async > bad requests > stop
// I/O: raw HTTP text over 127.0.0.1 > status code + body
// ===================================================================
const std = @import("std"); const serv = @import("sv-serv-loop.zig"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .port = 19877, .toke = "test-token-0123456789-abcdefghijklmn" };
fn thrMain(sv: *serv.Serv) void { serv.servStar(sv) catch {}; }
fn call(allo: std.mem.Allocator, iozz: std.Io, req: []const u8) ![]u8 { var addr = try std.Io.net.IpAddress.parseIp4("127.0.0.1", CF.port); var tries: usize = 0; var strm: ?std.Io.net.Stream = null; while (strm == null) { strm = addr.connect(iozz, .{ .mode = .stream }) catch { tries += 1; if (tries > 100) return error.NoServer; std.Io.sleep(iozz, .fromMilliseconds(50), .awake) catch {}; continue; }; } const conn = strm.?; defer conn.close(iozz); var wbuf: [1024]u8 = undefined; var writ = conn.writer(iozz, &wbuf); try writ.interface.writeAll(req); try writ.interface.flush(); var rbuf: [4096]u8 = undefined; var read = conn.reader(iozz, &rbuf); return read.interface.allocRemaining(allo, .limited(65536)); }
fn statOf(resp: []const u8) u16 { if (resp.len < 12) return 0; return std.fmt.parseInt(u16, resp[9..12], 10) catch 0; }
fn bodyOf(resp: []const u8) []const u8 { const idx = std.mem.indexOf(u8, resp, "\r\n\r\n") orelse return ""; return resp[idx + 4 ..]; }
const AUTH = "Authorization: Bearer " ++ CF.toke ++ "\r\n";
test "the runner end to end" { var aren = std.heap.ArenaAllocator.init(std.testing.allocator); defer aren.deinit(); const allo = aren.allocator(); const iozz = std.testing.io; const jobs = [_]cfgz.JobDef{ .{ .name = "ping" }, .{ .name = "other" } }; var sv: serv.Serv = .{ .gpaz = std.testing.allocator, .iozz = iozz, .conf = .{ .bind_host = "127.0.0.1", .jobs = &jobs, .head_dead_msec = 1000 }, .port = CF.port, .toke = CF.toke, .quie = true }; const thrd = try std.Thread.spawn(.{}, thrMain, .{&sv}); defer { serv.servStop(&sv); thrd.join(); }
const ping = try call(allo, iozz, "GET /ping HTTP/1.1\r\nHost: x\r\n\r\n"); try std.testing.expectEqual(@as(u16, 200), statOf(ping)); try std.testing.expect(std.mem.indexOf(u8, bodyOf(ping), "\"ok\":true") != null);
const noau = try call(allo, iozz, "POST /run/ping HTTP/1.1\r\nHost: x\r\n\r\n"); try std.testing.expectEqual(@as(u16, 401), statOf(noau));
const wron = try call(allo, iozz, "POST /run/ping HTTP/1.1\r\nHost: x\r\nAuthorization: Bearer nope\r\n\r\n"); try std.testing.expectEqual(@as(u16, 401), statOf(wron));
const nojb = try call(allo, iozz, "POST /run/nojob HTTP/1.1\r\nHost: x\r\n" ++ AUTH ++ "\r\n"); try std.testing.expectEqual(@as(u16, 404), statOf(nojb)); try std.testing.expect(std.mem.indexOf(u8, bodyOf(nojb), "unknown_job") != null);
const nouw = try call(allo, iozz, "POST /run/nojob HTTP/1.1\r\nHost: x\r\n\r\n"); try std.testing.expectEqual(@as(u16, 401), statOf(nouw));
const okay = try call(allo, iozz, "POST /run/ping HTTP/1.1\r\nHost: x\r\n" ++ AUTH ++ "\r\n"); try std.testing.expectEqual(@as(u16, 200), statOf(okay)); try std.testing.expect(std.mem.indexOf(u8, bodyOf(okay), "\"ok\":true") != null); try std.testing.expect(std.mem.indexOf(u8, bodyOf(okay), "ok ping at") != null); try std.testing.expect(std.mem.indexOf(u8, okay, CF.toke) == null);
const tik1 = try call(allo, iozz, "POST /run/ping HTTP/1.1\r\nHost: x\r\nX-Tick-Id: t-1\r\n" ++ AUTH ++ "\r\n"); try std.testing.expect(std.mem.indexOf(u8, bodyOf(tik1), "dup") == null); const tik2 = try call(allo, iozz, "POST /run/ping HTTP/1.1\r\nHost: x\r\nX-Tick-Id: t-1\r\n" ++ AUTH ++ "\r\n"); try std.testing.expectEqual(@as(u16, 200), statOf(tik2)); try std.testing.expect(std.mem.indexOf(u8, bodyOf(tik2), "\"dup\":true") != null);
const tqu2 = try call(allo, iozz, "POST /run/ping?tick=q-1 HTTP/1.1\r\nHost: x\r\n" ++ AUTH ++ "\r\n"); try std.testing.expect(std.mem.indexOf(u8, bodyOf(tqu2), "dup") == null); const tqu3 = try call(allo, iozz, "POST /run/ping?tick=q-1 HTTP/1.1\r\nHost: x\r\n" ++ AUTH ++ "\r\n"); try std.testing.expect(std.mem.indexOf(u8, bodyOf(tqu3), "\"dup\":true") != null);
const asyn = try call(allo, iozz, "POST /run/ping?wait=0 HTTP/1.1\r\nHost: x\r\n" ++ AUTH ++ "\r\n"); try std.testing.expectEqual(@as(u16, 202), statOf(asyn));
const getz = try call(allo, iozz, "GET /run/ping HTTP/1.1\r\nHost: x\r\n" ++ AUTH ++ "\r\n"); try std.testing.expectEqual(@as(u16, 404), statOf(getz));
const root = try call(allo, iozz, "GET / HTTP/1.1\r\nHost: x\r\n\r\n"); try std.testing.expectEqual(@as(u16, 404), statOf(root));
const chun = try call(allo, iozz, "POST /run/ping HTTP/1.1\r\nHost: x\r\nTransfer-Encoding: chunked\r\n\r\n"); try std.testing.expectEqual(@as(u16, 411), statOf(chun));
const huge = try call(allo, iozz, "POST /run/ping HTTP/1.1\r\nHost: x\r\nContent-Length: 999999\r\n\r\n"); try std.testing.expectEqual(@as(u16, 413), statOf(huge));
const bdok = try call(allo, iozz, "POST /run/ping HTTP/1.1\r\nHost: x\r\nContent-Length: 3\r\n" ++ AUTH ++ "\r\nx=1"); try std.testing.expectEqual(@as(u16, 200), statOf(bdok));
const bdsh = try call(allo, iozz, "POST /run/ping HTTP/1.1\r\nHost: x\r\nContent-Length: 10\r\n" ++ AUTH ++ "\r\nx=1"); try std.testing.expect(statOf(bdsh) != 200);
const junk = try call(allo, iozz, "\r\n\r\n"); try std.testing.expect(statOf(junk) != 200);
const aft = try call(allo, iozz, "GET /ping HTTP/1.1\r\nHost: x\r\n\r\n"); try std.testing.expectEqual(@as(u16, 200), statOf(aft)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
