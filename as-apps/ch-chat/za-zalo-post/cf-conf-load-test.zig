// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for config checks
// Flo: build inputs > call > assert
// I/O: fixed inputs (tests) > pass or fail
// Run: zig build test -Dfile=cf-conf-load-test.zig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const T = std.testing;
test "the shipped config loads and names a valid partner" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const conf = try cfgz.confLoad(aren.allocator(), T.io, "aa-conf-main.json"); try T.expect(conf.part_list.len > 0); try T.expect(cfgz.partOf(conf, conf.part_list[0].part_iden) != null); try T.expect(cfgz.partOf(conf, "pa_none") == null); }
test "unknown key, bad partner, bad hours and a template without its slot are refused" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const alo = aren.allocator(); for ([_][]const u8{ "{\"nope\":1}", "{\"part_list\":[{\"part_iden\":\"pa_../x\",\"part_fold\":\"a000/b000/c000\"}]}", "{\"part_list\":[{\"part_iden\":\"pa_ab\",\"part_fold\":\"a0/b0/c0\"}]}", "{\"hour_open\":9,\"hour_shut\":9}", "{\"send_argz\":[\"run\",\"send\",\"{name}\"]}", "{\"chek_argz\":[\"chek\"]}", "{\"post_cap_dayz\":0}", "{\"mess_cap_dayz\":0}", "{\"cons_argz\":[\"chek\"]}", "{\"diar_steps\":[{\"act\":\"text\"},{\"act\":\"post\",\"find\":[\"x\"]}]}", "{\"diar_steps\":[{\"act\":\"text\",\"need\":\"medi\"},{\"act\":\"pick\",\"find\":[\"x\"]},{\"act\":\"post\",\"find\":[\"x\"]}]}" }) |bad| try T.expectError(error.BadConfig, cfgz.confParse(alo, bad)); }
test "partner folder shape" { try T.expect(cfgz.foldOk("a001/b002/c003")); try T.expect(!cfgz.foldOk("b001/a002/c003")); try T.expect(!cfgz.foldOk("a001/b002/../x")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
