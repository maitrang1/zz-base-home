// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-buil-mani.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-buil-mani.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-buil-mani.zig");
const ds = zsrc.ds;
const Row = zsrc.Row;
const Manifest = zsrc.Manifest;
const load = zsrc.load;
const save = zsrc.save;
const Log = zsrc.Log;
const log = zsrc.log;
const index = zsrc.index;
test "manifest round trip per folder; no state yet reads as empty" {
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const io = std.testing.io;
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var rb: [1024]u8 = undefined;
const root = try a.dupe(u8, rb[0..try tmp.dir.realPath(io, &rb)]);
try std.testing.expectEqual(@as(usize, 0), (try load(a, root, "a.com", "deploy")).rows.len);
const rows = [_]Row{ .{ .rel = "b.html", .sha = "2", .size = 2, .step = "posts" }, .{ .rel = "_worker.js", .sha = "3", .size = 3, .step = "rules", .host = true }, .{ .rel = "a.css", .sha = "1", .size = 1, .step = "assets" } };
try save(io, a, root, "a.com", "deploy", &rows);
try save(io, a, root, "a.com", "deploy-stage", rows[0..1]);
const m = try load(a, root, "a.com", "deploy");
try std.testing.expectEqual(@as(usize, 3), m.rows.len);
try std.testing.expectEqualStrings("a.css", m.rows[0].rel);
try std.testing.expect(m.rows[2].host);
const ix = try index(a, m);
try std.testing.expect(ix.contains("@_worker.js") and ix.contains("b.html"));
try save(io, a, root, "a.com", "deploy", rows[0..1]);
try std.testing.expectEqual(@as(usize, 1), (try load(a, root, "a.com", "deploy")).rows.len);
try std.testing.expectEqual(@as(usize, 1), (try load(a, root, "a.com", "deploy-stage")).rows.len);
try log(io, a, root, "a.com", .{ .ts = 1, .run_id = "r", .dir = "deploy", .files = 3, .written = 3, .trashed = 0, .ok = true, .msg = "" });
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
