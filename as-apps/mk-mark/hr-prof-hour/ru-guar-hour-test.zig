// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the write guards
// Flo: all-closed week refused > day and week caps > cap 0 denies > first failing guard wins
// I/O: ru-guar-hour.zig only, no files
// Run: zig build test -Dfile=ru-guar-hour-test.zig
// ===================================================================
const std = @import("std"); const guar = @import("ru-guar-hour.zig"); const hol = @import("ru-hour-load.zig"); const cfgz = @import("cf-conf-load.zig");
const OPEN = [_]hol.Slot{.{ .open = 480, .clos = 1260 }};
const WEEK = [7][]const hol.Slot{ &OPEN, &.{}, &.{}, &.{}, &.{}, &.{}, &.{} };
const SHUT = [7][]const hol.Slot{ &.{}, &.{}, &.{}, &.{}, &.{}, &.{}, &.{} };
test "a week with one open day passes, an all-closed week never does" { const conf: cfgz.Conf = .{}; try std.testing.expect(guar.check(conf, .regu, WEEK, .{}).pass); const bad = guar.check(conf, .regu, SHUT, .{}); try std.testing.expect(!bad.pass); try std.testing.expectEqualStrings("allc", bad.code); try std.testing.expectEqualStrings("empt", guar.check(conf, .regu, null, .{}).code); try std.testing.expect(guar.weekOpen(WEEK)); try std.testing.expect(!guar.weekOpen(SHUT)); }
test "special days and attributes ignore the week rule" { const conf: cfgz.Conf = .{}; try std.testing.expect(guar.check(conf, .spec, null, .{}).pass); try std.testing.expect(guar.check(conf, .attr, null, .{}).pass); }
test "day and week caps stop at the limit, cap 0 denies, the day cap is checked first" { var conf: cfgz.Conf = .{}; conf.writ_dayz_maxz = 2; conf.writ_wekz_maxz = 5; try std.testing.expect(guar.check(conf, .spec, null, .{ .dayz = 1, .wekz = 4 }).pass); try std.testing.expectEqualStrings("capd", guar.check(conf, .spec, null, .{ .dayz = 2, .wekz = 2 }).code); try std.testing.expectEqualStrings("capw", guar.check(conf, .spec, null, .{ .dayz = 1, .wekz = 5 }).code); try std.testing.expectEqualStrings("capd", guar.check(conf, .spec, null, .{ .dayz = 2, .wekz = 5 }).code); conf.writ_dayz_maxz = 0; try std.testing.expectEqualStrings("capd", guar.check(conf, .attr, null, .{}).code); conf.writ_dayz_maxz = 2; conf.writ_wekz_maxz = 0; try std.testing.expectEqualStrings("capw", guar.check(conf, .attr, null, .{}).code); }
test "part tags are stable" { try std.testing.expectEqualStrings("regu", guar.tagOf(.regu)); try std.testing.expectEqualStrings("spec", guar.tagOf(.spec)); try std.testing.expectEqualStrings("attr", guar.tagOf(.attr)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
