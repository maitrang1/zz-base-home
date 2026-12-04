// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the upload caps
// Flo: under caps pass > day cap holds > week cap holds > a zero cap denies
// I/O: ru-phot-guar.zig only
// Run: zig build test -Dfile=ru-phot-guar-test.zig
// ===================================================================
const std = @import("std"); const guar = @import("ru-phot-guar.zig"); const cfgz = @import("cf-conf-load.zig");
test "under both caps passes" { const verd = guar.check(.{}, .{ .dayz = 1, .wekz = 4 }); try std.testing.expect(verd.pass and !verd.hold); }
test "the day cap and the week cap hold the photo for later, not block it" { const dayz = guar.check(.{}, .{ .dayz = 2, .wekz = 2 }); try std.testing.expect(!dayz.pass and dayz.hold); try std.testing.expectEqualStrings("capd", dayz.code); const wekz = guar.check(.{}, .{ .dayz = 0, .wekz = 5 }); try std.testing.expect(!wekz.pass and wekz.hold); try std.testing.expectEqualStrings("capw", wekz.code); }
test "a zero cap denies, even with nothing sent" { const conf: cfgz.Conf = .{ .uplo_dayz_maxz = 0 }; const verd = guar.check(conf, .{}); try std.testing.expect(!verd.pass and !verd.hold); try std.testing.expectEqualStrings("deny", verd.code); const conw: cfgz.Conf = .{ .uplo_wekz_maxz = 0 }; try std.testing.expectEqualStrings("deny", guar.check(conw, .{}).code); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
