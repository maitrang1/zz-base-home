// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the photo pick: magic bytes (JPEG, PNG, JPEG XL code stream + box), every JPEG/PNG kept whatever the name (10 at most), a .jxl name served by its .jpg, counts of JPEG XL and missing files
// Flo: bytes > kindOf; scratch files > pickOne
// I/O: scratch folder under .zig-cache/tmp only
// Run: zig build test -Dfile=ru-phot-pick-test.zig
// ===================================================================
const std = @import("std"); const ph = @import("ru-phot-pick.zig");
const tt = std.testing; const eq = tt.expectEqual;
test "kindOf: magic bytes, short or unknown = othr" { try eq(ph.Kind.jpeg, ph.kindOf("\xFF\xD8\xFF\xE1xx")); try eq(ph.Kind.png, ph.kindOf("\x89PNG\r\n\x1a\nxxxx")); try eq(ph.Kind.jxl, ph.kindOf("\xFF\x0A")); try eq(ph.Kind.jxl, ph.kindOf("\x00\x00\x00\x0cJXL \x0d\x0a\x87\x0a")); try eq(ph.Kind.othr, ph.kindOf("GIF89a")); try eq(ph.Kind.othr, ph.kindOf("\xFF")); try eq(ph.Kind.othr, ph.kindOf("")); }
test "pickOne: skips JPEG XL and missing, keeps real JPEG and PNG, even named .jxl" { var tmp = tt.tmpDir(.{}); defer tmp.cleanup(); var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const root = try std.Io.Dir.cwd().realPathFileAlloc(tt.io, try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{tmp.sub_path}), aa);
try tmp.dir.createDirPath(tt.io, "c/01"); try tmp.dir.writeFile(tt.io, .{ .sub_path = "c/01/a.jxl", .data = "\xFF\x0Ax" }); try tmp.dir.writeFile(tt.io, .{ .sub_path = "c/01/b.jxl", .data = "\xFF\xD8\xFFx" }); try tmp.dir.writeFile(tt.io, .{ .sub_path = "c/01/c.png", .data = "\x89PNG\r\n\x1a\nx" });
const one = try ph.pickOne(aa, tt.io, root, &.{ "c/01/a.jxl", "c/01/gone.jpg", "c/01/b.jxl", "c/01/c.png" }); var both = std.mem.splitScalar(u8, one.path, '|'); try tt.expect(std.mem.endsWith(u8, both.next().?, "b.jxl")); try tt.expect(std.mem.endsWith(u8, both.next().?, "c.png")); try tt.expect(both.next() == null); const same: [12][]const u8 = @splat("c/01/c.png"); const many = try ph.pickOne(aa, tt.io, root, &same); try eq(@as(usize, 10), many.take); try eq(@as(usize, 12), many.seen); try eq(@as(usize, 1), one.jxlz); try tt.expectEqualStrings("gone", one.lost); try eq(@as(usize, 4), one.seen);
const two = try ph.pickOne(aa, tt.io, root, &.{ "c/01/a.jxl", "c/01/gone.jpg" }); try tt.expectEqualStrings("", two.path); try eq(@as(usize, 1), two.jxlz); const none = try ph.pickOne(aa, tt.io, root, &.{}); try eq(@as(usize, 0), none.seen);
try tmp.dir.writeFile(tt.io, .{ .sub_path = "c/01/d.jpg", .data = "\xFF\xD8\xFFx" }); const conv = try ph.pickOne(aa, tt.io, root, &.{ "c/01/d.jxl", "c/01/e.jxl" }); try tt.expect(std.mem.endsWith(u8, conv.path, "d.jpg")); try eq(@as(usize, 1), conv.take); try eq(@as(usize, 0), conv.jxlz); try tt.expectEqualStrings("e", conv.lost); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
