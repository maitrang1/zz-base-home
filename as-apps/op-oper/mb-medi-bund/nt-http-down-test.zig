// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the one-GET downloader against the loopback fake CDN: file + hash, error codes, timeout, size cap, no connection
// Flo: mock server > down() into a scratch temp file > assert code, bytes, sha256, re-hash, errors
// I/O: scratch folder + loopback port only
// Run: zig build test -Dfile=nt-http-down-test.zig
// ===================================================================
const std = @import("std"); const nh = @import("nt-http-down.zig"); const ms = @import("te-mock-serv.zig");
const tt = std.testing; const Sha = std.crypto.hash.sha2.Sha256;
fn temp(ar: std.mem.Allocator, tmpz: *std.testing.TmpDir) ![]const u8 { return std.fmt.allocPrint(ar, ".zig-cache/tmp/{s}/x.part", .{tmpz.sub_path}); }
test "200: body streamed to the file, sha256 of the bytes, first bytes and type kept; the re-hash matches" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); var tmpz = tt.tmpDir(.{}); defer tmpz.cleanup(); var mk: ms.Mock = undefined; try mk.start(tt.io); defer mk.halt(); defer nh.waitIdle(tt.io, 10_000); const path = try temp(ar.allocator(), &tmpz);
const resp = try nh.down(tt.io, .{ .url = try mk.url(ar.allocator(), "/ok/a"), .path = path, .mill = 5000, .maxb = 1 << 20 }); try tt.expectEqual(@as(u16, 200), resp.code); try tt.expectEqual(@as(u64, ms.JPGA.len), resp.byte); try tt.expectEqualStrings("image/jpeg", resp.ctypOf()); try tt.expectEqualStrings(ms.JPGA, resp.headOf());
var want: [32]u8 = undefined; Sha.hash(ms.JPGA, &want, .{}); try tt.expectEqualSlices(u8, &want, &resp.hash); const back = try nh.hashFile(tt.io, path); try tt.expectEqualSlices(u8, &want, &back.hash); try tt.expectEqual(resp.byte, back.byte); try tt.expectEqual(@as(usize, 64), nh.hexOf(resp.hash).len); }
test "404 and 429 come back as codes, nothing is written" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); var tmpz = tt.tmpDir(.{}); defer tmpz.cleanup(); var mk: ms.Mock = undefined; try mk.start(tt.io); defer mk.halt(); defer nh.waitIdle(tt.io, 10_000); const path = try temp(ar.allocator(), &tmpz);
try tt.expectEqual(@as(u16, 404), (try nh.down(tt.io, .{ .url = try mk.url(ar.allocator(), "/gone"), .path = path, .mill = 5000, .maxb = 1 << 20 })).code); try tt.expectEqual(@as(u16, 429), (try nh.down(tt.io, .{ .url = try mk.url(ar.allocator(), "/rate"), .path = path, .mill = 5000, .maxb = 1 << 20 })).code); try tt.expectError(error.FileNotFound, std.Io.Dir.cwd().statFile(tt.io, path, .{})); }
test "a slow server hits the deadline; a huge file hits the cap; a closed port and a bad link fail" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); var tmpz = tt.tmpDir(.{}); defer tmpz.cleanup(); var mk: ms.Mock = undefined; try mk.start(tt.io); defer mk.halt(); defer nh.waitIdle(tt.io, 10_000); mk.slow = 1500; const path = try temp(ar.allocator(), &tmpz);
try tt.expectError(error.Timeout, nh.down(tt.io, .{ .url = try mk.url(ar.allocator(), "/slow"), .path = path, .mill = 300, .maxb = 1 << 20 })); try tt.expectError(error.TooBig, nh.down(tt.io, .{ .url = try mk.url(ar.allocator(), "/huge"), .path = path, .mill = 5000, .maxb = 1 << 20 })); try tt.expectError(error.BadUrl, nh.down(tt.io, .{ .url = "not a link", .path = path, .mill = 5000, .maxb = 1 << 20 }));
try tt.expectError(error.NetFail, nh.down(tt.io, .{ .url = "http://127.0.0.1:1/x", .path = path, .mill = 5000, .maxb = 1 << 20 })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
