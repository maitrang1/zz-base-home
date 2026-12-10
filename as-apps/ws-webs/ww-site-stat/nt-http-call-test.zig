// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for nt-http-call.zig
// Flo: alias every decl of the source > run its tests
// I/O: nt-http-call.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("nt-http-call.zig");
const HttpErro = zsrc.HttpErro;
const Req = zsrc.Req;
const Resp = zsrc.Resp;
const ST_RUN = zsrc.ST_RUN;
const ST_DONE = zsrc.ST_DONE;
const ST_GONE = zsrc.ST_GONE;
const CF = zsrc.CF;
const Job = zsrc.Job;
const ga = zsrc.ga;
const CapAlloc = zsrc.CapAlloc;
const jobFree = zsrc.jobFree;
const worker = zsrc.worker;
const attempt = zsrc.attempt;
const nowMs = zsrc.nowMs;
const dupHeaders = zsrc.dupHeaders;
const call = zsrc.call;
test "a 301 comes back with its Location, never followed; a body comes back whole" {
const ts = @import("te-test-serv.zig");
const rules = [_]ts.Rule{ .{ .status = 301, .headers = "Location: https://new.test/x?a=1\r\n" }, .{ .body = "{\"ok\":true}" } };
const s = try ts.Srv.start(std.testing.io, &rules);
defer s.stop();
var ub: [64]u8 = undefined;
const r = try call(std.testing.io, std.testing.allocator, .{ .url = s.url(&ub, "/old"), .timeout_s = 5 });
defer r.free(std.testing.allocator);
try std.testing.expectEqual(@as(u16, 301), r.status);
try std.testing.expectEqualStrings("https://new.test/x?a=1", r.location);
const p = try call(std.testing.io, std.testing.allocator, .{ .method = .POST, .url = s.url(&ub, "/api"), .body = "{\"q\":1}", .timeout_s = 5 });
defer p.free(std.testing.allocator);
try std.testing.expectEqualStrings("{\"ok\":true}", p.body);
try std.testing.expect(std.mem.indexOf(u8, s.lastReq(), "{\"q\":1}") != null);
}
test "a server that never answers in time is a Timeout" {
const ts = @import("te-test-serv.zig");
const rules = [_]ts.Rule{.{ .delay_ms = 2500, .body = "late" }};
const s = try ts.Srv.start(std.testing.io, &rules);
defer s.stop();
var ub: [64]u8 = undefined;
try std.testing.expectError(HttpErro.Timeout, call(std.testing.io, std.testing.allocator, .{ .url = s.url(&ub, "/slow"), .timeout_s = 1 }));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
