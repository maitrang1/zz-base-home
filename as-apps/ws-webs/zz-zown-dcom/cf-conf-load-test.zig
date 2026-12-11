// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the config loader
// Flo: defaults > unknown key > wrong type > range checks > list lookup
// I/O: cf-conf-load.zig pure functions
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const eq = std.testing.expectEqual; const eqs = std.testing.expectEqualStrings;
test "empty object gives the defaults" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const conf = try cfgz.confPars(arez.allocator(), "{}"); try eqs("https://zzown.com", conf.site_urlz); try eq(@as(u32, 86400), conf.cach_asst); try eq(@as(usize, 2), conf.base_jsxx.len); try eq(@as(usize, 0), conf.lang_list.len); }
test "values and lists are read" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const conf = try cfgz.confPars(arez.allocator(), "{\"cach_html\":60,\"lang_list\":[\"en\",\"vi\"],\"blog_orde\":[\"a\"]}"); try eq(@as(u32, 60), conf.cach_html); try std.testing.expect(cfgz.inLis(conf.lang_list, "vi")); try std.testing.expect(!cfgz.inLis(conf.lang_list, "fr")); try eq(@as(usize, 1), conf.blog_orde.len); }
test "unknown key, wrong type, bad range and bad url all refuse" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const aa = arez.allocator(); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"bogus_keyz\":1}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"cach_html\":\"x\"}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"cach_html\":99999999999}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"site_urlz\":\"http://zzown.com\"}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"site_urlz\":\"https://zzown.com/\"}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "{\"pags_time_mill\":5}")); try std.testing.expectError(error.BadConfig, cfgz.confPars(aa, "not json")); }
test "the shipped aa-conf-main.json parses" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const conf = try cfgz.confLoad(arez.allocator(), std.testing.io, "aa-conf-main.json"); try eq(@as(usize, 41), conf.lang_list.len); try eqs("zzown", conf.pags_proj_name); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
