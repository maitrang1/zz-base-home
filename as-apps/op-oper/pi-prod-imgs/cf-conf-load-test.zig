// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests of the AI chain settings: defaults, chai_orde, the loopback-only llama url, ranges, and which batch size the first backend picks
// Flo: parse small JSON > expect Conf or BadConfig
// I/O: strings only
// Run: zig build test -Dfile=cf-conf-load-test.zig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const tt = std.testing; const eq = tt.expectEqual; const eqs = tt.expectEqualStrings;
fn bad(aa: std.mem.Allocator, smar: []const u8) !void { const text = try std.fmt.allocPrint(aa, "{{\"smar\":{s}}}", .{smar}); try tt.expectError(error.BadConfig, cfgz.confPars(aa, text)); }
test "defaults: llama first, loopback 4008, batches of 4" { var arez = std.heap.ArenaAllocator.init(tt.allocator); defer arez.deinit(); const aa = arez.allocator(); const conf = try cfgz.confPars(aa, "{}"); try eq(@as(usize, 2), conf.smar.chai_orde.len); try eqs("llam", conf.smar.chai_orde[0]); try eqs("http://127.0.0.1:4008", conf.smar.llam_url); try eq(@as(u32, 4), cfgz.shotOf(conf)); }
test "claude first uses shot_maxz; a llama-only chain uses llam_shot" { var arez = std.heap.ArenaAllocator.init(tt.allocator); defer arez.deinit(); const aa = arez.allocator(); const one = try cfgz.confPars(aa, "{\"shot_maxz\":7,\"smar\":{\"chai_orde\":[\"clau\"]}}"); try eq(@as(u32, 7), cfgz.shotOf(one)); const two = try cfgz.confPars(aa, "{\"shot_maxz\":7,\"smar\":{\"chai_orde\":[\"llam\"],\"llam_shot\":2}}"); try eq(@as(u32, 2), cfgz.shotOf(two)); }
test "bad chain, url and ranges are refused" { var arez = std.heap.ArenaAllocator.init(tt.allocator); defer arez.deinit(); const aa = arez.allocator(); try bad(aa, "{\"chai_orde\":[]}"); try bad(aa, "{\"chai_orde\":[\"gpt\"]}"); try bad(aa, "{\"chai_orde\":[\"llam\",\"llam\"]}"); try bad(aa, "{\"chai_orde\":[\"llam\",\"clau\",\"llam\"]}"); try bad(aa, "{\"llam_url\":\"http://example.com:4008\"}"); try bad(aa, "{\"llam_url\":\"http://127.0.0.1:4008/\"}"); try bad(aa, "{\"llam_url\":\"http://127.0.0.1:\"}"); try bad(aa, "{\"llam_url\":\"https://127.0.0.1:4008\"}"); try bad(aa, "{\"llam_secs\":4}"); try bad(aa, "{\"llam_shot\":0}"); try bad(aa, "{\"llam_shot\":21}"); }
test "loopUrl accepts 127.0.0.1 and localhost with a numeric port only" { try eq(true, cfgz.loopUrl("http://localhost:4008")); try eq(true, cfgz.loopUrl("http://127.0.0.1:1")); try eq(false, cfgz.loopUrl("http://127.0.0.1:80a")); try eq(false, cfgz.loopUrl("http://127.0.0.1.evil.com:80")); try eq(false, cfgz.loopUrl("")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
