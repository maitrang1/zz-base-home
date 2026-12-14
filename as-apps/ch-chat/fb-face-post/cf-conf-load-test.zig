// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for settings: defaults, strict keys, ranges, shipped file
// Flo: JSON text > confPars > Conf or BadConfig
// I/O: in-memory text and the shipped aa-conf-main.json
// Run: zig build test -Dfile=cf-conf-load-test.zig
// ===================================================================
const std = @import("std"); const tt = std.testing; const eq = tt.expectEqual; const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig");
fn bad(aa: std.mem.Allocator, text: []const u8) !void { try tt.expectError(error.BadConfig, cfgz.confPars(aa, text)); }
test "defaults, strict keys, ranges, partners" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try eq(@as(u32, 3), (try cfgz.confPars(aa, "{}")).run_maxz); try bad(aa, "{\"oops\":1}"); try bad(aa, "{\"run_maxz\":0}"); try bad(aa, "{\"tick_maxz\":0}"); try bad(aa, "{\"part_list\":[{\"iden\":\"p\",\"fold\":\"a000/b000/c000\",\"acct\":\"all\"}]}"); try bad(aa, "{\"gap_secs_minz\":200}"); try bad(aa, "{\"fbzz_exez_wind\":\"\"}"); try bad(aa, "{\"part_list\":[{\"iden\":\"a b\",\"fold\":\"a000/b000/c000\"}]}"); try bad(aa, "{\"part_list\":[{\"iden\":\"p\",\"fold\":\"../../x\"}]}"); try bad(aa, "{\"part_list\":[{\"iden\":\"p\",\"fold\":\"a000/b000/c000\"},{\"iden\":\"p\",\"fold\":\"a000/b000/c001\"}]}"); const conf = try cfgz.confPars(aa, "{\"part_list\":[{\"iden\":\"p\",\"fold\":\"a000/b000/c000\"}]}"); try tt.expect(cfgz.partFind(conf, "p") != null); try tt.expect(cfgz.partFind(conf, "q") == null); }
test "the shipped config loads and the partner folder follows the repo path" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const conf = try cfgz.confLoad(aa, tt.io, "aa-conf-main.json"); try tt.expect(conf.part_list.len > 0); const d = try dirs.dirsOf(aa, conf, conf.part_list[0], false, "/home/u"); const data = try std.mem.replaceOwned(u8, aa, d.data, "\\", "/"); try tt.expect(std.mem.startsWith(u8, data, "/home/u/.zz-base-part/pn-part-data/a000/b000/c000/")); try tt.expect(std.mem.endsWith(u8, data, "/APPs-zzOWN.com/ch-chat/fb-face-post/data")); try tt.expect(std.mem.endsWith(u8, d.grop, "grou-list.json")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
