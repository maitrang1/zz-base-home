// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the audit history file
// Flo: missing = empty > append keeps old lines > bad line = BadHist > latest per location and site
// I/O: st-hist-file.zig only
// Run: zig build test -Dfile=st-hist-file-test.zig
// ===================================================================
const std = @import("std"); const hist = @import("st-hist-file.zig");
test "append keeps old lines, latest picks the last per location and site" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const dirz = try std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}/data", .{tmpz.sub_path}); const path = try std.fmt.allocPrint(allo, "{s}/audit.ndj", .{dirz}); try std.testing.expectEqual(@as(usize, 0), (try hist.load(allo, std.testing.io, path)).len);
try hist.append(allo, std.testing.io, dirz, path, &.{ .{ .tims = 1, .loca = "a", .site = "x", .stat = "diff" }, .{ .tims = 1, .loca = "a", .site = "y", .stat = "ok" } }); try hist.append(allo, std.testing.io, dirz, path, &.{}); try hist.append(allo, std.testing.io, dirz, path, &.{.{ .tims = 2, .loca = "a", .site = "x", .stat = "ok", .gnam = "Tên \"quote\"" }}); const list = try hist.load(allo, std.testing.io, path); try std.testing.expectEqual(@as(usize, 3), list.len); const last = try hist.latest(allo, list); try std.testing.expectEqual(@as(usize, 2), last.len); try std.testing.expectEqualStrings("ok", last[0].stat); try std.testing.expectEqual(@as(i64, 2), last[0].tims); try std.testing.expectEqualStrings("Tên \"quote\"", last[0].gnam); }
test "a broken or keyless line is BadHist" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const path = try std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}/h.ndj", .{tmpz.sub_path}); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = path, .data = "{\"loca\":\"a\",\"site\":\"x\"}\n{oops\n" }); try std.testing.expectError(error.BadHist, hist.load(allo, std.testing.io, path)); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = path, .data = "{\"loca\":\"a\"}\n" }); try std.testing.expectError(error.BadHist, hist.load(allo, std.testing.io, path)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
