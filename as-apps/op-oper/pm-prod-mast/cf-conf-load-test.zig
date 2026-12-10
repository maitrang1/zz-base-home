// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for config load: defaults, the shipped file, unknown keys at both levels, range checks
// Flo: parse json text > assert Conf or BadConfig
// I/O: the shipped aa-conf-main.json (read-only) + strings
// Run: zig build test -Dfile=cf-conf-load-test.zig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const tt = std.testing;
fn pars(text: []const u8) !void { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); _ = try cfgz.confPars(ar.allocator(), text); }
test "empty object = defaults; a missing file = defaults" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const conf = try cfgz.confPars(ar.allocator(), "{}"); try tt.expectEqual(@as(u32, 30), conf.file_maxz_mebi); try tt.expectEqual(@as(u32, 50), conf.list_maxz); try tt.expectEqual(@as(usize, 0), conf.nich_list.map.count()); try tt.expect(!cfgz.partReady(conf)); const miss = try cfgz.confLoad(ar.allocator(), tt.io, "no-such-file.json"); try tt.expectEqual(@as(u32, 30), miss.file_maxz_mebi); }
test "the shipped file loads: partner ready, cars niche with its rules, the trash root set" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const conf = try cfgz.confLoad(ar.allocator(), tt.io, "aa-conf-main.json"); const nich = try cfgz.nichFind(conf, "cars"); try tt.expectEqual(@as(u32, 12), nich.medi_prod_maxz); try tt.expectEqual(@as(u32, 3), nich.band_minz); try tt.expectEqual(@as(u32, 10), nich.typo_fact); try tt.expect(cfgz.partReady(conf)); try tt.expect(std.mem.endsWith(u8, conf.dele_root_wind, "zz-dele-auto")); try tt.expectError(error.NoNich, cfgz.nichFind(conf, "bike")); }
test "unknown keys refused at both levels" { try tt.expectError(error.BadConfig, pars("{\"list_max\":1}")); try tt.expectError(error.BadConfig, pars("{\"nich_list\":{\"cars\":{\"band_min\":3}}}")); try tt.expectError(error.BadConfig, pars("nope")); try tt.expectError(error.BadConfig, pars("{\"list_maxz\":\"x\"}")); }
test "range checks: niche id, photo cap, band minimum, typo factor, file cap, list cap, partner, trash root" { for ([_][]const u8{ "{\"nich_list\":{\"Cars\":{}}}", "{\"nich_list\":{\"cars\":{\"medi_prod_maxz\":101}}}", "{\"nich_list\":{\"cars\":{\"band_minz\":1}}}", "{\"nich_list\":{\"cars\":{\"typo_fact\":1}}}", "{\"file_maxz_mebi\":0}", "{\"list_maxz\":1001}", "{\"part_fold\":\"a1/b2/c3\"}", "{\"part_iden\":\"a b\"}", "{\"dele_root_wind\":\"\"}", "{\"data_loca_unix\":\"\"}" }) |item| try tt.expectError(error.BadConfig, pars(item));
try pars("{\"nich_list\":{\"cars\":{\"medi_prod_maxz\":0,\"band_minz\":2,\"typo_fact\":100},\"hous\":{}},\"file_maxz_mebi\":500,\"list_maxz\":1}"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
