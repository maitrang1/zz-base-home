// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ru-limi-guar.zig
// Flo: alias every decl of the source > run its tests
// I/O: ru-limi-guar.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ru-limi-guar.zig");
const bc = zsrc.bc;
const cl = zsrc.cl;
const os = zsrc.os;
const Line = zsrc.Line;
const Res = zsrc.Res;
const HINT = zsrc.HINT;
const add = zsrc.add;
const check = zsrc.check;
test "a site over the file limit fails with a hint; 80% warns" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var site = @import("cf-site-conf.zig").Site{};
site.domain.primary = "a.com";
var cfg = cl.Config{};
cfg.limits.pages.files = 5;
var msg: []const u8 = "";
var b = try bc.init(std.testing.io, a, cfg, site, "/nonexistent-website-root", "a.com", .{}, &msg);
var files: [6]os.OutFile = undefined;
for (&files, 0..) |*f, i| f.* = .{ .rel = try std.fmt.allocPrint(a, "f{d}", .{i}), .data = "x", .size = 1, .step = "posts", .class = .html };
const ok = check(&b, files[0..4]);
try std.testing.expect(!ok.failed);
try std.testing.expectEqual(@as(usize, 1), b.warns.items.len);
const bad = check(&b, &files);
try std.testing.expect(bad.failed);
try std.testing.expect(std.mem.indexOf(u8, bad.msg, "files limit: 6 of 5") != null);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
