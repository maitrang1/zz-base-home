// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the vault tar: round trip, limits, hostile input
// Flo: pack > unpack > compare | long names split | bad sum, size, path refused
// I/O: in-memory entries > pass or fail
// Run: zig build test --build-file E:\zz-base-home\as-apps\os-syst\wo-work-mode\build.zig
// ===================================================================
const std = @import("std");
const tarz = @import("ut-tarz-pack.zig");
test "round trip keeps path, mtime and bytes, including empty and binary files" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
const binz = [_]u8{ 0, 1, 2, 255, 13, 10 };
const pack = try tarz.pack(allo, &.{ .{ .path = "a.env", .mtim = 1_700_000_123, .data = "TOKEN=x\n" }, .{ .path = "as-apps/ws-webs/aa-zown-dcom/config.secrets.json", .mtim = 5, .data = "" }, .{ .path = "oci/key.pem", .mtim = 0, .data = &binz } });
try std.testing.expectEqual(@as(usize, 0), pack.len % 512);
const back = try tarz.unpack(allo, pack);
try std.testing.expectEqual(@as(usize, 3), back.len);
try std.testing.expectEqualStrings("a.env", back[0].path);
try std.testing.expectEqual(@as(i64, 1_700_000_123), back[0].mtim);
try std.testing.expectEqualStrings("TOKEN=x\n", back[0].data);
try std.testing.expectEqualStrings("as-apps/ws-webs/aa-zown-dcom/config.secrets.json", back[1].path);
try std.testing.expectEqual(@as(usize, 0), back[1].data.len);
try std.testing.expectEqualSlices(u8, &binz, back[2].data);
}
test "an empty list packs to two zero blocks and unpacks to nothing" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const pack = try tarz.pack(arna.allocator(), &.{});
try std.testing.expectEqual(@as(usize, 1024), pack.len);
try std.testing.expectEqual(@as(usize, 0), (try tarz.unpack(arna.allocator(), pack)).len);
}
test "a path over 100 bytes uses the ustar prefix; one that cannot split is refused" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
const dirz = try allo.alloc(u8, 120);
@memset(dirz, 'd');
const long = try std.mem.concat(allo, u8, &.{ dirz, "/file.json" });
const back = try tarz.unpack(allo, try tarz.pack(allo, &.{.{ .path = long, .mtim = 1, .data = "x" }}));
try std.testing.expectEqualStrings(long, back[0].path);
const flat = try allo.alloc(u8, 130);
@memset(flat, 'f');
try std.testing.expect(!tarz.pathSafe(flat));
try std.testing.expectError(tarz.Erro.BadPath, tarz.pack(allo, &.{.{ .path = flat, .mtim = 1, .data = "x" }}));
}
test "unsafe paths are refused on pack" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
for ([_][]const u8{ "../x", "a/../b", "/etc/x", "a\\b", "c:/x", "a//b", "./a", "" }) |path| try std.testing.expectError(tarz.Erro.BadPath, tarz.pack(allo, &.{.{ .path = path, .mtim = 1, .data = "x" }}));
try std.testing.expect(tarz.pathSafe("a/b.c"));
}
test "a changed byte fails the checksum; a cut or oversize body fails; a traversal name fails" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
const pack = try tarz.pack(allo, &.{.{ .path = "abc", .mtim = 1, .data = "hello" }});
const bent = try allo.dupe(u8, pack);
bent[1] = 'X';
try std.testing.expectError(tarz.Erro.BadTar, tarz.unpack(allo, bent));
try std.testing.expectError(tarz.Erro.BadTar, tarz.unpack(allo, pack[0..600]));
try std.testing.expectError(tarz.Erro.BadTar, tarz.unpack(allo, pack[0..100]));
const evil = try allo.dupe(u8, pack);
@memcpy(evil[0..3], "../");
var summ: u64 = 0;
@memset(evil[148..156], ' ');
for (evil[0..512]) |byte| summ += byte;
_ = try std.fmt.bufPrint(evil[148..155], "{o:0>6}\x00", .{summ});
try std.testing.expectError(tarz.Erro.BadPath, tarz.unpack(allo, evil));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
