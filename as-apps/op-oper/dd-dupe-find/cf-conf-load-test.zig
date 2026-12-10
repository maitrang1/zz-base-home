// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for config load: defaults, the shipped file, niche keys with defaults, unknown keys at both levels, range checks, link swap pairs
// Flo: JSON text > confPars > Conf or BadConfig
// I/O: in-memory JSON + the shipped aa-conf-main.json (read-only)
// Run: zig build test -Dfile=cf-conf-load-test.zig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
const tt = std.testing;
fn pars(text: []const u8) !cfgz.Conf { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); _ = try cfgz.confPars(ar.allocator(), text); return .{}; }
test "empty object = defaults; a missing file = defaults" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const conf = try cfgz.confPars(ar.allocator(), "{}"); try tt.expectEqual(@as(u32, 40), conf.hash_runz_maxz); try tt.expectEqual(@as(u32, 4), conf.phot_bund_maxz); try tt.expectEqual(@as(usize, 3), conf.urlz_swap.len); const miss = try cfgz.confLoad(ar.allocator(), tt.io, "no-such-file.json"); try tt.expectEqual(@as(u32, 400), miss.hash_dayz_maxz); }
test "the shipped file loads: cars niche with brands, price fields in order, rule defaults" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const conf = try cfgz.confLoad(ar.allocator(), tt.io, "aa-conf-main.json"); const nich = try cfgz.nichFind(conf, "cars"); try tt.expect(nich.bran_list.len > 20); try tt.expectEqualStrings("pric_priv", nich.pric_fild[0]); try tt.expectEqual(@as(u32, 70), nich.scor_higz); try tt.expectEqual(@as(u32, 45), nich.scor_lowz); try tt.expect(cfgz.partReady(conf)); try tt.expectError(error.NoNich, cfgz.nichFind(conf, "bike")); }
test "unknown keys refused at both levels" { try tt.expectError(error.BadConfig, pars("{\"hash_runz\":1}")); try tt.expectError(error.BadConfig, pars("{\"nich_list\":{\"cars\":{\"scor_high\":80}}}")); }
test "modl_list entries are [word, brand, model], all filled" { try tt.expectError(error.BadConfig, pars("{\"nich_list\":{\"cars\":{\"modl_list\":[[\"vf7\",\"vinfast\"]]}}}")); try tt.expectError(error.BadConfig, pars("{\"nich_list\":{\"cars\":{\"modl_list\":[[\"vf7\",\"\",\"vf7\"]]}}}")); }
test "range checks: scores, weights, dHash bits, typo factor, caps, pace, swap pairs, hosts, niche id" { try tt.expectError(error.BadConfig, pars("{\"nich_list\":{\"cars\":{\"scor_lowz\":70,\"scor_higz\":70}}}")); try tt.expectError(error.BadConfig, pars("{\"nich_list\":{\"cars\":{\"wegt_text\":101}}}")); try tt.expectError(error.BadConfig, pars("{\"nich_list\":{\"cars\":{\"dhas_maxz\":21}}}")); try tt.expectError(error.BadConfig, pars("{\"nich_list\":{\"cars\":{\"typo_fact\":1}}}"));
try tt.expectError(error.BadConfig, pars("{\"nich_list\":{\"Cars\":{}}}")); try tt.expectError(error.BadConfig, pars("{\"hash_runz_maxz\":0}")); try tt.expectError(error.BadConfig, pars("{\"pace_shor_mill\":100}")); try tt.expectError(error.BadConfig, pars("{\"pace_shor_mill\":3000,\"pace_long_mill\":2000}")); try tt.expectError(error.BadConfig, pars("{\"phot_bund_maxz\":21}")); try tt.expectError(error.BadConfig, pars("{\"urlz_swap\":[[\"a\"]]}")); try tt.expectError(error.BadConfig, pars("{\"urlz_swap\":[[\"\",\"b\"]]}")); try tt.expectError(error.BadConfig, pars("{\"host_list\":[\"https://zdn.vn\"]}")); try tt.expectError(error.BadConfig, pars("{\"host_list\":[]}"));
_ = try pars("{\"nich_list\":{\"cars\":{\"wegt_text\":0,\"dhas_maxz\":0}},\"urlz_swap\":[]}"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
