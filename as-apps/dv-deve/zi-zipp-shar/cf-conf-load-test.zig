// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the config loader
// Flo: defaults > good file > unknown key > bad range
// I/O: JSON text > Conf or error.BadConfig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const eq = std.testing.expectEqual; const eqs = std.testing.expectEqualStrings;
test "defaults are valid and the shipped file parses" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); try cfgz.confChek(.{}); const byte = @embedFile("aa-conf-main.json"); const conf = try cfgz.confPars(arez.allocator(), byte); try eq(@as(u32, 4), conf.list_deep); try eq(true, cfgz.inLis(conf.skip_dirz, "node_modules")); }
test "unknown key and bad values are refused" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const aa = arez.allocator(); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"nope\":1}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"list_deep\":0}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"skip_dirz\":[\"a/b\"]}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"skip_extz\":[\"log\"]}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "not json")); }
test "partial file keeps the other defaults" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const conf = try cfgz.confPars(arez.allocator(), "{\"list_deep\":2}"); try eq(@as(u32, 2), conf.list_deep); try eq(@as(u32, 64), conf.file_maxm); try eqs("~/.zz-base-home-tena/as-apps/dv-deve/zi-zipp-shar", conf.data_dirz_unix); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
