// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for argument parsing and per-command flag guards
// Flo: argv > argsRead > guard > ok or BadUsage
// I/O: in-memory argv only
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const tt = std.testing; const eq = tt.expectEqual; const eqs = tt.expectEqualStrings; const ta = @import("ct-ctrl-args.zig"); const main = @import("ct-ctrl-main.zig");
fn bad(aa: std.mem.Allocator, argv: []const []const u8) !void { const args = ta.argsRead(aa, argv) catch |err| { try eq(error.BadUsage, err); return; }; try tt.expectError(error.BadUsage, main.guard(args)); }
fn good(aa: std.mem.Allocator, argv: []const []const u8) !void { try main.guard(try ta.argsRead(aa, argv)); }
test "flags, values, repeated --media" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const a = try ta.argsRead(aa, &.{ "grou", "--part", "p", "--text", "t", "--media", "a.jpg", "--media", "b.jpg", "--tag", "car", "--live", "--json" }); try eqs("a.jpg,b.jpg", a.media); try eqs("car", a.tag); try eq(true, a.live); const s = try ta.argsRead(aa, &.{ "settle", "abc", "--part", "p", "--stat", "sent" }); try eqs("abc", s.keyz); }
test "each command takes only its own flags" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try good(aa, &.{"status"}); try good(aa, &.{ "prof", "--part", "p", "--text", "t", "--media", "m" }); try good(aa, &.{ "page", "--part", "p", "--text", "t", "--media", "m", "--url", "/x" }); try good(aa, &.{ "mpla", "--part", "p", "--text", "t", "--media", "m", "--title", "T", "--price", "5", "--tag", "x" }); try good(aa, &.{ "list", "--part", "p", "--stat", "pend", "--max", "5" });
try bad(aa, &.{"boat"}); try bad(aa, &.{ "status", "--live" }); try bad(aa, &.{"list"}); try bad(aa, &.{ "prof", "--part", "p", "--text", "t" }); try bad(aa, &.{ "prof", "--part", "p", "--text", "t", "--media", "m", "--tag", "x" }); try bad(aa, &.{ "grou", "--part", "p", "--text", "t", "--media", "m", "--price", "5" }); try bad(aa, &.{ "grou", "--part", "p", "--text", "t", "--media", "m", "--url", "/x" }); try bad(aa, &.{ "mpla", "--part", "p", "--text", "t", "--media", "m" }); try bad(aa, &.{ "list", "--part", "p", "--text", "t" }); try bad(aa, &.{ "settle", "k", "--part", "p", "--stat", "skip" }); try bad(aa, &.{ "prof", "--live", "--dry-run" }); try bad(aa, &.{ "prof", "--part" }); try bad(aa, &.{ "prof", "--oops" }); try bad(aa, &.{ "prof", "extra" }); try bad(aa, &.{ "list", "--part", "p", "--max", "0" }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
