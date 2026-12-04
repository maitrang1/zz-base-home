// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the config loader
// Flo: defaults > shipped file > unknown key > bad values > loopback rule
// I/O: JSON text > Conf or error.BadConfig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const eq = std.testing.expectEqual; const eqs = std.testing.expectEqualStrings;
test "defaults are valid and the shipped file parses" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); try cfgz.confChek(.{}); const conf = try cfgz.confPars(arez.allocator(), @embedFile("aa-conf-main.json")); try eqs("http://127.0.0.1:8000", conf.serv_urlz); try eq(@as(u32, 3), conf.reqs_trys); try eq(true, cfgz.inLis(conf.skip_lang, "en")); }
test "unknown key, bad range, non-local url are refused" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const aa = arez.allocator(); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"nope\":1}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"reqs_trys\":0}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"reqs_tmom\":5}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"serv_urlz\":\"http://example.com:8000\"}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"serv_urlz\":\"http://127.0.0.1:8000/\"}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"glos_name\":\"a/b.json\"}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "x")); }
test "localhost is allowed; partial file keeps defaults" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const conf = try cfgz.confPars(arez.allocator(), "{\"serv_urlz\":\"http://localhost:9000\",\"reqs_trys\":5}"); try eq(@as(u32, 5), conf.reqs_trys); try eq(@as(u32, 180000), conf.reqs_tmom); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
