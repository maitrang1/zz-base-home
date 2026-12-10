// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for argument parsing: flags, values, settle code, refused words and values
// Flo: argv > argsRead > Args or BadUsage
// I/O: in-memory argv only
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const ta = @import("ct-ctrl-args.zig");
const tt = std.testing; const eq = tt.expectEqual;
fn bad(argv: []const []const u8) !void { try tt.expectError(error.BadUsage, ta.argsRead(argv)); }
test "flags and values" { const a = try ta.argsRead(&.{ "runz", "--nich", "cars", "--live", "--json", "--conf", "c.json" }); try tt.expectEqualStrings("runz", a.cmdz); try tt.expectEqualStrings("cars", a.nich); try eq(true, a.live); try eq(true, a.json); try tt.expectEqualStrings("c.json", a.conf);
const s = try ta.argsRead(&.{ "settle", "C_1", "--chan", "shor", "--stat", "sent" }); try tt.expectEqualStrings("C_1", s.code); try tt.expectEqualStrings("shor", s.chan); try tt.expectEqualStrings("sent", s.stat); const l = try ta.argsRead(&.{ "list", "--max", "7", "--stat", "skip" }); try eq(@as(?u32, 7), l.maxz); }
test "refused" { try bad(&.{ "runz", "--nich" }); try bad(&.{ "runz", "--what" }); try bad(&.{ "runz", "extra" }); try bad(&.{ "list", "--max", "0" }); try bad(&.{ "list", "--max", "x" }); try bad(&.{ "list", "--stat", "done" }); try bad(&.{ "settle", "C", "--chan", "FBMP" }); try bad(&.{ "settle", "C", "--chan", "fb" }); try bad(&.{ "settle", "C", "D" }); try bad(&.{ "runz", "--live", "--dry-run" }); var long: [65]u8 = @splat('a'); try bad(&.{ "settle", &long }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
