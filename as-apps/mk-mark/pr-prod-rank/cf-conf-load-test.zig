// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for settings and args: defaults pass, every range refused, slot hours ascending, paths per niche; flags and refused words
// Flo: JSON text > confPars > Conf or BadConfig; Conf > dirsOf; argv > argsRead
// I/O: in-memory text only
// Run: zig build test -Dfile=cf-conf-load-test.zig
// ===================================================================
const std = @import("std"); const cf = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const ta = @import("ct-ctrl-args.zig");
const tt = std.testing; const eq = tt.expectEqual;
fn bad(text: []const u8) !void { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); try tt.expectError(error.BadConfig, cf.confPars(ar.allocator(), text)); }
test "defaults pass; values read" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); try cf.confChek(.{}); const c = try cf.confPars(ar.allocator(), "{\"slot_list\":[7,12],\"slot_maxz\":1,\"day_maxz\":2}"); try eq(@as(usize, 2), c.slot_list.len); try eq(@as(u32, 2), c.day_maxz); }
test "refused: unknown key, ranges, slots, partner, niche" { try bad("{\"what\":1}"); try bad("{\"slot_list\":[]}"); try bad("{\"slot_list\":[9,9]}"); try bad("{\"slot_list\":[13,9]}"); try bad("{\"slot_list\":[24]}"); try bad("{\"slot_maxz\":0}"); try bad("{\"day_maxz\":101}"); try bad("{\"nich_list\":{\"cars\":{\"fres_days\":0}}}"); try bad("{\"nich_list\":{\"cars\":{\"pric_band\":91}}}"); try bad("{\"nich_list\":{\"cars\":{\"redo_maxz\":0}}}"); try bad("{\"nich_list\":{\"cars\":{\"what\":1}}}"); try bad("{\"nich_list\":{\"a b\":{}}}"); try bad("{\"fres_days\":30}"); try bad("{\"utcz_mins\":-721}"); try bad("{\"list_maxz\":0}"); try bad("{\"part_fold\":\"x\"}"); try bad("{\"nich_list\":[\"a b\"]}"); try bad("{\"data_loca_unix\":\"\"}"); }
test "dirsOf: NoPart; pp ledger, pm DB, pick DB per niche" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectError(error.NoPart, dirs.dirsOf(aa, .{}, false, "/h", "cars")); const d = try dirs.dirsOf(aa, .{ .data_loca_unix = "~/r", .part_iden = "pa_x", .part_fold = "a001/b002/c003" }, false, "/h", "cars"); const sep = std.fs.path.sep_str;
try tt.expect(std.mem.endsWith(u8, d.ppdb, "mk-mark" ++ sep ++ "pp-post-send" ++ sep ++ "data" ++ sep ++ "pp-post-send-cars.db")); try tt.expect(std.mem.endsWith(u8, d.pmdb, "pm-prod-mast-cars.db")); try tt.expect(std.mem.endsWith(u8, d.outz, "pr-prod-rank" ++ sep ++ "data" ++ sep ++ "pr-prod-rank-cars.db")); try tt.expect(std.mem.startsWith(u8, d.outz, "/h" ++ sep ++ "r")); }
test "args: flags, values, refused" { const a = try ta.argsRead(&.{ "runz", "--nich", "cars", "--live", "--json" }); try tt.expectEqualStrings("cars", a.nich); try eq(true, a.live); try eq(@as(?u32, 9), (try ta.argsRead(&.{ "list", "--max", "9" })).maxz); for ([_][]const []const u8{ &.{ "runz", "--nich" }, &.{ "runz", "--x" }, &.{ "runz", "y" }, &.{ "list", "--max", "0" }, &.{ "runz", "--live", "--dry-run" } }) |argv| try tt.expectError(error.BadUsage, ta.argsRead(argv)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
