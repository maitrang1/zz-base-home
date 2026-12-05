// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for vault disk side: skip list, scan, base, safe writes
// Flo: patterns > scan scratch secr > base round trip > atomic write > aside moves with clash suffix > race check
// I/O: scratch dir under .zig-cache/tmp > pass or fail
// Run: zig build test --build-file E:\zz-base-home\as-apps\os-syst\wo-work-mode\build.zig
// ===================================================================
const std = @import("std");
const disk = @import("ru-vaul-disk.zig");
const SKIP = [_][]const u8{ "base/", "zz-dele-auto/", "vaul-id*", "**/logs/", "*.log", "*.db-wal", "*.part" };
fn put(tmp: *std.testing.TmpDir, path: []const u8, data: []const u8) !void {
if (std.fs.path.dirname(path)) |parn| try tmp.dir.createDirPath(std.testing.io, parn);
try tmp.dir.writeFile(std.testing.io, .{ .sub_path = path, .data = data });
}
fn read(allo: std.mem.Allocator, path: []const u8) ![]u8 { return std.Io.Dir.cwd().readFileAlloc(std.testing.io, path, allo, .limited(1 << 20)); }
test "skip patterns: folder prefix, any-depth folder, basename glob, exact name" {
try std.testing.expect(disk.pattMatch("base/mani.txt", "base/"));
try std.testing.expect(!disk.pattMatch("database/x", "base/"));
try std.testing.expect(!disk.pattMatch("base", "base/"));
try std.testing.expect(disk.pattMatch("gcloud/logs/2026/a.txt", "**/logs/"));
try std.testing.expect(!disk.pattMatch("gcloud/logs", "**/logs/"));
try std.testing.expect(disk.pattMatch("a/b/run.log", "*.log"));
try std.testing.expect(!disk.pattMatch("a/b/run.logx", "*.log"));
try std.testing.expect(disk.pattMatch("as-apps/x/vaul-id.txt", "vaul-id*"));
try std.testing.expect(disk.pattMatch("oci/config", "oci/config"));
try std.testing.expect(disk.pattMatch("x/config", "config"));
try std.testing.expect(disk.pattMatch("a/b/c.json", "a/*.json"));
try std.testing.expect(!disk.pattMatch("x", ""));
try std.testing.expect(disk.listMatch("db.db-wal", &SKIP));
try std.testing.expect(!disk.listMatch("db.db", &SKIP));
}
test "scan: forward slashes, skips, oversize and too-long names held, sha and size right" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
try put(&tmp, "as-apps/ws-webs/a.env", "K=1\n");
try put(&tmp, "gcloud/logs/x.txt", "log");
try put(&tmp, "run.log", "log");
try put(&tmp, "base/mani.txt", "x");
try put(&tmp, "big.bin", "0123456789ABCDEF");
const flat = try allo.alloc(u8, 130);
@memset(flat, 'f');
try put(&tmp, flat, "x");
const root = try std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}", .{tmp.sub_path});
const scan = try disk.scan(allo, std.testing.io, root, &SKIP, 10);
try std.testing.expectEqual(@as(usize, 1), scan.items.len);
try std.testing.expectEqualStrings("as-apps/ws-webs/a.env", scan.items[0].path);
try std.testing.expectEqual(@as(u64, 4), scan.items[0].size);
try std.testing.expectEqualStrings(try disk.shaHex(allo, "K=1\n"), scan.items[0].shaz);
try std.testing.expectEqualStrings("K=1\n", scan.data.get("as-apps/ws-webs/a.env").?);
try std.testing.expectEqual(@as(usize, 2), scan.hold.len);
for (scan.hold) |path| try std.testing.expect(std.mem.eql(u8, path, "big.bin") or std.mem.eql(u8, path, flat));
const none = try disk.scan(allo, std.testing.io, try std.fmt.allocPrint(allo, "{s}/no-such", .{root}), &SKIP, 10);
try std.testing.expectEqual(@as(usize, 0), none.items.len);
}
test "base: missing file is empty, write then read round trips, bad lines ignored" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const file = try std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}/base/mani.txt", .{tmp.sub_path});
try std.testing.expectEqual(@as(u32, 0), (try disk.baseRead(allo, std.testing.io, file)).count());
var mapz = std.StringHashMap([]const u8).init(allo);
try mapz.put("b/x.env", try disk.shaHex(allo, "1"));
try mapz.put("a.env", try disk.shaHex(allo, "2"));
try disk.baseWrit(allo, std.testing.io, file, &mapz);
const text = try read(allo, file);
try std.testing.expect(std.mem.startsWith(u8, text[65..], "a.env\n"));
const back = try disk.baseRead(allo, std.testing.io, file);
try std.testing.expectEqual(@as(u32, 2), back.count());
try std.testing.expectEqualStrings(mapz.get("b/x.env").?, back.get("b/x.env").?);
try put(&tmp, "base/bad.txt", "short\tx\nno tab here\n");
try std.testing.expectEqual(@as(u32, 0), (try disk.baseRead(allo, std.testing.io, try std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}/base/bad.txt", .{tmp.sub_path}))).count());
}
test "atomic write replaces content and leaves no part file" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const file = try std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}/d/e/f.env", .{tmp.sub_path});
try disk.atomWrit(allo, std.testing.io, file, "one");
try disk.atomWrit(allo, std.testing.io, file, "two");
try std.testing.expectEqualStrings("two", try read(allo, file));
try std.testing.expectError(error.FileNotFound, std.Io.Dir.cwd().statFile(std.testing.io, try std.fmt.allocPrint(allo, "{s}.part", .{file}), .{}));
}
test "aside: move keeps both on a clash (stamp, then -2); write never overwrites" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const root = try std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}", .{tmp.sub_path});
const trsh = try std.fmt.allocPrint(allo, "{s}/trsh", .{root});
const stmp = try disk.stamShort(allo, 1_700_000_000);
try std.testing.expectEqualStrings("_231114_221320", stmp);
try put(&tmp, "a/k.env", "v1");
const one = try disk.asideMove(allo, std.testing.io, root, trsh, "a/k.env", stmp);
try put(&tmp, "a/k.env", "v2");
const two = try disk.asideMove(allo, std.testing.io, root, trsh, "a/k.env", stmp);
try put(&tmp, "a/k.env", "v3");
const thr = try disk.asideMove(allo, std.testing.io, root, trsh, "a/k.env", stmp);
try std.testing.expect(std.mem.endsWith(u8, one, "k.env"));
try std.testing.expect(std.mem.endsWith(u8, two, "k.env_231114_221320"));
try std.testing.expect(std.mem.endsWith(u8, thr, "k.env_231114_221320-2"));
try std.testing.expectEqualStrings("v1", try read(allo, one));
try std.testing.expectEqualStrings("v3", try read(allo, thr));
const wone = try disk.asideWrit(allo, std.testing.io, trsh, "a/k.env", "far", stmp);
try std.testing.expect(std.mem.endsWith(u8, wone, "k.env_231114_221320-3"));
try std.testing.expectEqualStrings("far", try read(allo, wone));
}
test "race check: same size and mtime passes, changed or appeared file fails" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const root = try std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}", .{tmp.sub_path});
try std.testing.expect(try disk.raceFree(allo, std.testing.io, root, "x.env", null));
try put(&tmp, "x.env", "abc");
const info = try tmp.dir.statFile(std.testing.io, "x.env", .{});
try std.testing.expect(!(try disk.raceFree(allo, std.testing.io, root, "x.env", null)));
try std.testing.expect(try disk.raceFree(allo, std.testing.io, root, "x.env", .{ .path = "x.env", .shaz = "", .mtim = info.mtime.toSeconds(), .size = 3 }));
try std.testing.expect(!(try disk.raceFree(allo, std.testing.io, root, "x.env", .{ .path = "x.env", .shaz = "", .mtim = info.mtime.toSeconds(), .size = 4 })));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
