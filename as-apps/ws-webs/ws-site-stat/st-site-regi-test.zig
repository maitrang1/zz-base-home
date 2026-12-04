// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for st-site-regi.zig
// Flo: alias every decl of the source > run its tests
// I/O: st-site-regi.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("st-site-regi.zig");
const jl = zsrc.jl;
const fa = zsrc.fa;
const sc = zsrc.sc;
const CF = zsrc.CF;
const Row = zsrc.Row;
const regPath = zsrc.regPath;
const siteDir = zsrc.siteDir;
const sitePath = zsrc.sitePath;
const cfgPath = zsrc.cfgPath;
const urlsPath = zsrc.urlsPath;
const load = zsrc.load;
const rowLess = zsrc.rowLess;
const save = zsrc.save;
const find = zsrc.find;
const loadSite = zsrc.loadSite;
test "registry round trip: missing = empty, saved sorted, duplicates refused" {
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const io = std.testing.io;
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var rb: [1024]u8 = undefined;
const root = try a.dupe(u8, rb[0..try tmp.dir.realPath(io, &rb)]);
var d = jl.Diag{};
try std.testing.expectEqual(@as(usize, 0), (try load(io, a, root, &d)).len);
try save(io, a, root, &.{ .{ .id = "b.com", .enabled = true }, .{ .id = "a.com" } });
const rows = try load(io, a, root, &d);
try std.testing.expectEqualStrings("a.com", rows[0].id);
try std.testing.expect(rows[1].enabled);
try std.testing.expectEqual(@as(?usize, 1), find(rows, "b.com"));
try fa.writeAtomic(io, a, try regPath(a, root), "[{\"id\":\"a.com\"},{\"id\":\"a.com\"}]");
try std.testing.expectError(error.ConfigValue, load(io, a, root, &d));
try fa.writeAtomic(io, a, try regPath(a, root), "[{\"id\":\"a.com\",\"on\":true}]");
try std.testing.expectError(error.UnknownField, load(io, a, root, &d));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
