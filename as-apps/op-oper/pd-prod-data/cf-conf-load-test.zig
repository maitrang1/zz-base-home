// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Config tests: defaults, the shipped file, refused values, --pool
// Flo: JSON text > confPars > assert
// I/O: the repo aa-conf-main.json (read-only)
// Run: zig build test -Dfile=cf-conf-load-test.zig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
const tt = std.testing; const eq = tt.expectEqual;
test "defaults and the shipped file are valid; every shipped source fits under the attach limit" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try cfgz.confChek(.{}); const conf = try cfgz.confLoad(aa, tt.io, "aa-conf-main.json"); try eq(@as(usize, 10), conf.sorc_list.len); try eq(@as(u32, 2), conf.phot_mini); for (conf.sorc_list) |src| try tt.expect(std.mem.indexOf(u8, src.path, "pp-prod-part") == null); try tt.expect(cfgz.partReady(conf)); try tt.expect(cfgz.nichHas(conf, "cars")); try tt.expect(!cfgz.nichHas(conf, "boat")); }
test "bad values are refused" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); for ([_][]const u8{ "{\"nope\":1}", "{\"sorc_list\":[]}", "{\"sorc_list\":[{\"name\":\"mb\",\"path\":\"a.db\"}]}", "{\"sorc_list\":[{\"name\":\"pm\",\"path\":\"../a.db\"}]}", "{\"sorc_list\":[{\"name\":\"pm\",\"path\":\"C:/a.db\"}]}", "{\"sorc_list\":[{\"name\":\"pm\",\"path\":\"a.db\"},{\"name\":\"pm\",\"path\":\"b.db\"}]}", "{\"sorc_list\":[{\"name\":\"pm\",\"path\":\"a.db\"},{\"name\":\"prod\",\"path\":\"b.db\"}]}", "{\"sale_stat\":[\"x' OR 1\"]}", "{\"sale_stat\":[]}", "{\"nich_list\":[\"../x\"]}", "{\"list_maxz\":0}" }) |text| try tt.expectError(error.BadConfig, cfgz.confPars(aa, text)); }
test "--pool switches the partner and refuses a bad value" { var conf: cfgz.Conf = .{}; try cfgz.poolSet(&conf, "pa_two:a000/b000/c000"); try tt.expectEqualStrings("pa_two", conf.part_iden); for ([_][]const u8{ "pa_two", "pa_two:", ":a000/b000/c000", "../x:a000/b000/c000" }) |text| try tt.expectError(error.BadConfig, cfgz.poolSet(&conf, text)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
