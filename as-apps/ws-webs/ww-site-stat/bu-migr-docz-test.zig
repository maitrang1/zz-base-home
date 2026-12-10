// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-migr-docz.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-migr-docz.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-migr-docz.zig");
const sc = zsrc.sc;
const gaps = zsrc.gaps;
const text = zsrc.text;
test "MIGRATE.md names the target gaps and the host files" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
var s = sc.Site{};
s.domain.primary = "a.com";
const t = try text(ar.allocator(), s, "s3", &.{"s3-meta.json"});
try std.testing.expect(std.mem.indexOf(u8, t, "HTTP only") != null);
try std.testing.expect(std.mem.indexOf(u8, t, "`host/s3-meta.json`") != null);
try std.testing.expect(std.mem.indexOf(u8, t, "Change of Address") != null);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
