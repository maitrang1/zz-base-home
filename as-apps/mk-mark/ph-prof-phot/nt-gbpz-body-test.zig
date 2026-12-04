// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the media create body
// Flo: category + ref + caption > no caption = no field > Vietnamese and quotes stay valid JSON
// I/O: nt-gbpz-body.zig only
// Run: zig build test -Dfile=nt-gbpz-body-test.zig
// ===================================================================
const std = @import("std"); const body = @import("nt-gbpz-body.zig");
test "the body names PHOTO, the category, the upload ref and the caption" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const text = try body.bodyBuil(ar.allocator(), .{ .cate = "COVER", .desc = "Quán \"Bà Tư\"" }, "RN1"); try std.testing.expectEqualStrings("{\"mediaFormat\":\"PHOTO\",\"locationAssociation\":{\"category\":\"COVER\"},\"dataRef\":{\"resourceName\":\"RN1\"},\"description\":\"Quán \\\"Bà Tư\\\"\"}", text); const valu = try std.json.parseFromSliceLeaky(std.json.Value, ar.allocator(), text, .{}); try std.testing.expectEqualStrings("Quán \"Bà Tư\"", valu.object.get("description").?.string); }
test "no caption means no description field at all" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const text = try body.bodyBuil(ar.allocator(), .{}, "RN2"); try std.testing.expect(std.mem.indexOf(u8, text, "description") == null); try std.testing.expect(std.mem.indexOf(u8, text, "\"ADDITIONAL\"") != null); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
