// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the rename step
// Flo: plain rename > no overwrite > case-only on this OS > predicate
// I/O: tmp dir > pass or fail
// Run: zig build test --build-file E:\zz-base-home\as-apps\os-syst\rr-name-upda\build.zig
// ===================================================================
const std = @import("std");
const rena = @import("rn-rena-appl.zig");
const osys = @import("ut-osys-adap.zig");
const fake = @import("te-mach-fake.zig");
const make = @import("te-ctxz-make.zig");
fn nameIn(allo: std.mem.Allocator, tmp: *std.testing.TmpDir, sub: []const u8) !?[]u8 {
var dirz = try tmp.dir.openDir(std.testing.io, sub, .{ .iterate = true });
defer dirz.close(std.testing.io);
var iter = dirz.iterate();
if (try iter.next(std.testing.io)) |entr| return try allo.dupe(u8, entr.name);
return null;
}
test "plain rename moves a folder with its files" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const root = try fake.rootOf(allo, &tmp);
try fake.putz(&tmp, "p/old/x.txt", "x");
var aw: std.Io.Writer.Allocating = .init(allo);
const ctxz = try make.make(allo, &aw.writer, root, .{}, false);
try rena.renaDo(&ctxz, try std.fmt.allocPrint(allo, "{s}/p/old", .{root}), try std.fmt.allocPrint(allo, "{s}/p/new", .{root}), "t");
try std.testing.expect(fake.hasz(&tmp, "p/new/x.txt") and !fake.hasz(&tmp, "p/old/x.txt"));
}
test "never overwrites an existing target" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const root = try fake.rootOf(allo, &tmp);
try fake.putz(&tmp, "p/a.txt", "A");
try fake.putz(&tmp, "p/b.txt", "B");
var aw: std.Io.Writer.Allocating = .init(allo);
const ctxz = try make.make(allo, &aw.writer, root, .{}, false);
try std.testing.expectError(error.PathAlreadyExists, rena.renaDo(&ctxz, try std.fmt.allocPrint(allo, "{s}/p/a.txt", .{root}), try std.fmt.allocPrint(allo, "{s}/p/b.txt", .{root}), "t"));
try std.testing.expectEqualStrings("A", try fake.readz(allo, &tmp, "p/a.txt"));
try std.testing.expectEqualStrings("B", try fake.readz(allo, &tmp, "p/b.txt"));
}
test "a missing source is an error" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const root = try fake.rootOf(allo, &tmp);
try fake.dirz(&tmp, "p");
var aw: std.Io.Writer.Allocating = .init(allo);
const ctxz = try make.make(allo, &aw.writer, root, .{}, false);
try std.testing.expectError(error.FileNotFound, rena.renaDo(&ctxz, try std.fmt.allocPrint(allo, "{s}/p/none", .{root}), try std.fmt.allocPrint(allo, "{s}/p/new", .{root}), "t"));
}
test "case-only rename changes the stored name" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const root = try fake.rootOf(allo, &tmp);
try fake.putz(&tmp, "p/old/x.txt", "x");
var aw: std.Io.Writer.Allocating = .init(allo);
const ctxz = try make.make(allo, &aw.writer, root, .{}, false);
try rena.renaDo(&ctxz, try std.fmt.allocPrint(allo, "{s}/p/old", .{root}), try std.fmt.allocPrint(allo, "{s}/p/OLD", .{root}), "t");
try std.testing.expectEqualStrings("OLD", (try nameIn(allo, &tmp, "p")).?);
try std.testing.expect(!fake.hasz(&tmp, "p/old.rn-t"));
try std.testing.expectEqualStrings("x", try fake.readz(allo, &tmp, "p/OLD/x.txt"));
}
test "caseOnly predicate follows the OS rule" {
const win: osys.Osys = .{ .wind = true, .caze = true };
const nix: osys.Osys = .{ .wind = false, .caze = false };
try std.testing.expect(rena.caseOnly(win, "E:/p/old", "E:/p/OLD"));
try std.testing.expect(!rena.caseOnly(win, "E:/p/old", "E:/p/old"));
try std.testing.expect(!rena.caseOnly(win, "E:/p/old", "E:/p/new"));
try std.testing.expect(!rena.caseOnly(nix, "/p/old", "/p/OLD"));
}
test "a leftover temp name blocks a case-only rename on a case-blind OS" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const root = try fake.rootOf(allo, &tmp);
try fake.putz(&tmp, "p/old/x.txt", "x");
try fake.putz(&tmp, "p/old.rn-t", "squatter");
var aw: std.Io.Writer.Allocating = .init(allo);
const ctxz = try make.make(allo, &aw.writer, root, .{}, false);
if (!ctxz.osy.caze) return error.SkipZigTest;
try std.testing.expectError(rena.Erro.TempExists, rena.renaDo(&ctxz, try std.fmt.allocPrint(allo, "{s}/p/old", .{root}), try std.fmt.allocPrint(allo, "{s}/p/OLD", .{root}), "t"));
try std.testing.expect(fake.hasz(&tmp, "p/old/x.txt"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
