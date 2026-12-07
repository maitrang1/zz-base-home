// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for config load, defaults and range checks
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
test "missing file returns defaults" { const conf = try cfgz.confLoad(std.testing.allocator, std.testing.io, ".zig-cache/tmp/no-such-conf.json"); try std.testing.expectEqual(@as(u32, 5000), conf.busy_msec); }
test "confKeyz flags an unknown key" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const keyz = cfgz.confKeyz(ar.allocator(), "{\"bogus\":1}"); try std.testing.expectEqualStrings("bogus", keyz.?); try std.testing.expect(cfgz.confKeyz(ar.allocator(), "{\"busy_msec\":1}") == null); }
test "confPars rejects unknown key" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); try std.testing.expectError(error.BadConfig, cfgz.confPars(ar.allocator(), "{\"bogus\":1}")); }
test "confPars rejects bad JSON" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); try std.testing.expectError(error.BadConfig, cfgz.confPars(ar.allocator(), "not json")); }
test "confChek rejects out-of-range busy_msec" { var conf: cfgz.Conf = .{}; conf.busy_msec = 1; try std.testing.expectError(error.BadConfig, cfgz.confChek(conf)); }
test "confChek rejects bad sync mode" { var conf: cfgz.Conf = .{}; conf.sqli_sync_mode = "BOGUS"; try std.testing.expectError(error.BadConfig, cfgz.confChek(conf)); }
test "confChek rejects empty plat_list" { var conf: cfgz.Conf = .{}; conf.plat_list = &.{}; try std.testing.expectError(error.BadConfig, cfgz.confChek(conf)); }
test "confChek rejects duplicate plat_list entries" { var conf: cfgz.Conf = .{}; conf.plat_list = &.{ "direct", "direct" }; try std.testing.expectError(error.BadConfig, cfgz.confChek(conf)); }
test "confChek rejects bad amnt_maxz and retr_grac_days" { var c1: cfgz.Conf = .{}; c1.amnt_maxz = 0; try std.testing.expectError(error.BadConfig, cfgz.confChek(c1)); var c2: cfgz.Conf = .{}; c2.retr_grac_days = 9999; try std.testing.expectError(error.BadConfig, cfgz.confChek(c2)); }
test "confChek accepts defaults" { try cfgz.confChek(.{}); }
test "dataDirz and inbxDirz pick by OS" { const conf: cfgz.Conf = .{}; const dirz = cfgz.dataDirz(conf); try std.testing.expect(dirz.len > 0); const inbx = cfgz.inbxDirz(conf); try std.testing.expect(inbx.len == 1); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
