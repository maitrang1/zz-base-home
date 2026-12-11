// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for settings: defaults pass, unknown key and every range refused, partner and niche checks, paths per niche
// Flo: JSON text > confPars > Conf or BadConfig; Conf > dirsOf
// I/O: in-memory text only
// Run: zig build test -Dfile=cf-conf-load-test.zig
// ===================================================================
const std = @import("std"); const cf = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig");
const tt = std.testing; const eq = tt.expectEqual;
fn bad(text: []const u8) !void { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); try tt.expectError(error.BadConfig, cf.confPars(ar.allocator(), text)); }
test "defaults pass; values read" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); try cf.confChek(.{}); const c = try cf.confPars(ar.allocator(), "{\"run_maxz\":3,\"nich_list\":[\"cars\",\"home\"],\"part_iden\":\"pa_x\",\"part_fold\":\"a001/b002/c003\"}"); try eq(@as(u32, 3), c.run_maxz); try eq(true, cf.nichHas(c, "home")); try eq(false, cf.nichHas(c, "boat")); try eq(true, cf.partReady(c)); try eq(false, cf.partReady(.{})); }
test "refused: unknown key, bad JSON, ranges, partner, niche, empty path" { try bad("{\"what\":1}"); try bad("{"); try bad("{\"tool_secs\":5}"); try bad("{\"tool_secs\":3601}"); try bad("{\"run_maxz\":0}"); try bad("{\"run_maxz\":21}"); try bad("{\"rest_mins\":1441}"); try bad("{\"utcz_mins\":900}"); try bad("{\"list_maxz\":0}"); try bad("{\"part_iden\":\"a b\"}"); try bad("{\"part_fold\":\"a000/b000\"}"); try bad("{\"nich_list\":[]}"); try bad("{\"nich_list\":[\"Cars\"]}"); try bad("{\"fbzz_exez_wind\":\"\"}"); }
test "dirsOf: no partner = NoPart; paths per niche under the partner folder" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectError(error.NoPart, dirs.dirsOf(aa, .{}, false, "/h", "cars")); const d = try dirs.dirsOf(aa, .{ .data_loca_unix = "~/r", .part_iden = "pa_x", .part_fold = "a001/b002/c003" }, false, "/h", "cars");
const sep = std.fs.path.sep_str; try tt.expect(std.mem.endsWith(u8, d.pqdb, "pa_x" ++ sep ++ "APPs-zzOWN.com" ++ sep ++ "mk-mark" ++ sep ++ "pq-prod-queu" ++ sep ++ "data" ++ sep ++ "pq-prod-queu-cars.db")); try tt.expect(std.mem.endsWith(u8, d.pmdb, "op-oper" ++ sep ++ "pm-prod-mast" ++ sep ++ "data" ++ sep ++ "pm-prod-mast-cars.db")); try tt.expect(std.mem.endsWith(u8, d.outz, "pp-post-send" ++ sep ++ "data" ++ sep ++ "pp-post-send-cars.db")); try tt.expect(std.mem.indexOf(u8, d.outz, "a001" ++ sep ++ "b002" ++ sep ++ "c003") != null); try tt.expectEqualStrings("fb-face-webs", d.fbex); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
