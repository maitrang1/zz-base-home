// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for config load: defaults, the shipped file, unknown keys at every level, range checks
// Flo: parse json text > assert Conf or BadConfig
// I/O: the shipped aa-conf-main.json (read-only) + strings
// Run: zig build test -Dfile=cf-conf-load-test.zig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const tt = std.testing;
fn pars(text: []const u8) !void { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); _ = try cfgz.confPars(ar.allocator(), text); }
fn chan(comptime body: []const u8) []const u8 { return "{\"nich_list\":{\"cars\":{\"chan_list\":{\"shor\":" ++ body ++ "}}}}"; }
test "empty object = defaults; the shipped file loads with shor" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const conf = try cfgz.confPars(aa, "{}"); try tt.expectEqual(@as(i32, 420), conf.utcz_mins); try tt.expectEqualStrings("lw-clai-chec", conf.tool_unix.lwcc); const real = try cfgz.confLoad(aa, tt.io, "aa-conf-main.json"); const cars = try cfgz.nichFind(real, "cars"); try tt.expect(cars.chan_list.map.get("shor") != null); try tt.expectError(error.NoNich, cfgz.nichFind(real, "bike")); }
test "a channel with defaults loads" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const conf = try cfgz.confPars(ar.allocator(), chan("{}")); const one = (try cfgz.nichFind(conf, "cars")).chan_list.map.get("shor").?; try tt.expectEqualStrings("facebook", one.labl_chan); try tt.expectEqualStrings("post", one.labl_kind); }
test "unknown keys refused at top, tools, niche and channel level" { try tt.expectError(error.BadConfig, pars("{\"zzzz\":1}")); try tt.expectError(error.BadConfig, pars("{\"tool_wind\":{\"zzzz\":\"x\"}}")); try tt.expectError(error.BadConfig, pars("{\"nich_list\":{\"cars\":{\"zzzz\":1}}}")); try tt.expectError(error.BadConfig, pars(chan("{\"zzzz\":1}"))); }
test "range and shape checks" { for ([_][]const u8{ "{\"nich_list\":{\"cars\":{\"chan_list\":{}}}}", chan("{\"labl_chan\":\"Face Book\"}"), chan("{\"labl_kind\":\"\"}"),"{\"nich_list\":{\"cars\":{\"chan_list\":{\"FB\":{}}}}}", "{\"utcz_mins\":900}", "{\"tool_secs\":1}", "{\"list_maxz\":0}","{\"tool_wind\":{\"lwcc\":\"\"}}", "{\"part_fold\":\"x\"}" }) |text| try tt.expectError(error.BadConfig, pars(text)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
