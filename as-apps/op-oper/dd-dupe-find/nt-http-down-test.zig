// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the in-memory HTTP GET: body + type, codes without a body, Location kept, deadline, byte cap, bad link, closed port
// Flo: loopback mock > down > Resp or typed error; bodies freed with bodyFree
// I/O: loopback port only
// Run: zig build test -Dfile=nt-http-down-test.zig
// ===================================================================
const std = @import("std"); const nh = @import("nt-http-down.zig"); const ms = @import("te-mock-serv.zig");
const tt = std.testing;
test "200: the whole body in memory, type kept" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); var mk: ms.Mock = undefined; try mk.start(tt.io); defer mk.halt(); defer nh.waitIdle(tt.io, 10_000);
var resp = try nh.down(tt.io, .{ .url = try mk.url(aa, "/gr/jpg/4.jpg"), .mill = 5000, .maxb = 1 << 20 }); defer nh.bodyFree(&resp); try tt.expectEqual(@as(u16, 200), resp.code); try tt.expectEqualStrings("image/jpeg", resp.ctypOf()); try tt.expectEqualSlices(u8, try ms.jpegOf(aa, 4, false), resp.body); }
test "404, 429 and 301 come back as codes without a body; 301 keeps its Location" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); var mk: ms.Mock = undefined; try mk.start(tt.io); defer mk.halt(); defer nh.waitIdle(tt.io, 10_000);
try tt.expectEqual(@as(u16, 404), (try nh.down(tt.io, .{ .url = try mk.url(aa, "/gone"), .mill = 5000, .maxb = 1 << 20 })).code); try tt.expectEqual(@as(u16, 429), (try nh.down(tt.io, .{ .url = try mk.url(aa, "/rate"), .mill = 5000, .maxb = 1 << 20 })).code); const move = try nh.down(tt.io, .{ .url = try mk.url(aa, "/move/a"), .mill = 5000, .maxb = 1 << 20 }); try tt.expectEqual(@as(u16, 301), move.code); try tt.expectEqual(@as(usize, 0), move.body.len); try tt.expectEqualStrings(try mk.url(aa, "/gr/jpg/1.jpg"), move.locaOf()); }
test "a slow server hits the deadline; a huge file hits the cap; a closed port and a bad link fail" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); var mk: ms.Mock = undefined; try mk.start(tt.io); defer mk.halt(); defer nh.waitIdle(tt.io, 10_000); mk.slow = 1500;
try tt.expectError(error.Timeout, nh.down(tt.io, .{ .url = try mk.url(aa, "/slow"), .mill = 300, .maxb = 1 << 20 })); try tt.expectError(error.TooBig, nh.down(tt.io, .{ .url = try mk.url(aa, "/huge"), .mill = 5000, .maxb = 1 << 20 })); try tt.expectError(error.BadUrl, nh.down(tt.io, .{ .url = "not a link", .mill = 5000, .maxb = 1 << 20 })); try tt.expectError(error.NetFail, nh.down(tt.io, .{ .url = "http://127.0.0.1:1/x", .mill = 5000, .maxb = 1 << 20 })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
