// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the group list file and its filters
// Flo: JSON text > pars > rows or BadList
// I/O: in-memory and scratch files only
// Run: zig build test -Dfile=ru-grou-list-test.zig
// ===================================================================
const std = @import("std"); const tt = std.testing; const eq = tt.expectEqual; const gl = @import("ru-grou-list.zig");
fn bad(aa: std.mem.Allocator, text: []const u8) !void { try tt.expectError(error.BadList, gl.pars(aa, text)); }
test "rows, unknown key, bad url and bad name refused, missing file = none" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const rows = try gl.pars(aa, "[{\"url\":\"https://www.facebook.com/groups/1\",\"name\":\"A\",\"tags\":[\"car\"],\"regi\":\"north\"}]"); try eq(@as(usize, 1), rows.len); try bad(aa, "{}"); try bad(aa, "[{\"url\":\"/groups/1\",\"name\":\"A\",\"oops\":1}]"); try bad(aa, "[{\"url\":\"https://evil.example/groups/1\",\"name\":\"A\"}]"); try bad(aa, "[{\"url\":\"/groups/1\",\"name\":\"a|b\"}]"); try bad(aa, "[{\"url\":\"/groups/1\",\"name\":\"\"}]"); try eq(@as(usize, 0), (try gl.load(aa, tt.io, "no-such-list.json")).len); }
test "tag and region" { const one = gl.Grou{ .url = "/groups/1", .name = "A", .tags = &.{"Car"} }; try eq(true, gl.tagHit(one, "")); try eq(true, gl.tagHit(one, "car")); try eq(false, gl.tagHit(one, "bike")); try eq(true, gl.regiOk("", "south")); try eq(true, gl.regiOk("north", "")); try eq(true, gl.regiOk("North", "north")); try eq(false, gl.regiOk("north", "south")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
