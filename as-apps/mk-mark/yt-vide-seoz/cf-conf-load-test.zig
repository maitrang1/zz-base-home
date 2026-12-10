// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for settings and args: defaults pass, every range refused, paths per niche; flags, show code, refused words
// Flo: JSON text > confPars > Conf or BadConfig; Conf > dirsOf; argv > argsRead
// I/O: in-memory text only
// Run: zig build test -Dfile=cf-conf-load-test.zig
// ===================================================================
const std = @import("std"); const cf = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const ta = @import("ct-ctrl-args.zig");
const tt = std.testing; const eq = tt.expectEqual;
fn bad(text: []const u8) !void { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); try tt.expectError(error.BadConfig, cf.confPars(ar.allocator(), text)); }
test "defaults pass; values read" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); try cf.confChek(.{}); const c = try cf.confPars(ar.allocator(), "{\"copy_chan\":\"yout\",\"run_maxz\":3,\"base_tags\":[\"a\"],\"cont_line\":\"Zalo\",\"shor_tag\":false}"); try tt.expectEqualStrings("yout", c.copy_chan); try eq(@as(u32, 3), c.run_maxz); try eq(false, c.shor_tag); }
test "refused: unknown key, ranges, channel, tags, partner, niche" { try bad("{\"what\":1}"); try bad("{\"copy_chan\":\"sho\"}"); try bad("{\"copy_chan\":\"SHOR\"}"); try bad("{\"run_maxz\":0}"); try bad("{\"titl_maxz\":101}"); try bad("{\"titl_maxz\":19}"); try bad("{\"desc_maxz\":5001}"); try bad("{\"tags_maxz\":0}"); try bad("{\"tags_chrz\":501}"); try bad("{\"base_tags\":[\"\"]}"); try bad("{\"cpsz_secs\":4}"); try bad("{\"utcz_mins\":900}"); try bad("{\"list_maxz\":0}"); try bad("{\"part_fold\":\"x\"}"); try bad("{\"nich_list\":[\"A\"]}"); }
test "dirsOf: NoPart; rf, sc, pm sources and the SEO DB per niche" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectError(error.NoPart, dirs.dirsOf(aa, .{}, false, "/h", "cars")); const d = try dirs.dirsOf(aa, .{ .data_loca_unix = "~/r", .part_iden = "pa_x", .part_fold = "a001/b002/c003" }, false, "/h", "cars"); const sep = std.fs.path.sep_str;
try tt.expect(std.mem.endsWith(u8, d.rfdb, "mk-mark" ++ sep ++ "rf-prom-rank" ++ sep ++ "data" ++ sep ++ "rf-prom-rank-cars.db")); try tt.expect(std.mem.endsWith(u8, d.scdb, "dc-docs" ++ sep ++ "sc-scri-writ" ++ sep ++ "data" ++ sep ++ "sc-scri-writ-cars.db")); try tt.expect(std.mem.endsWith(u8, d.pmdb, "pm-prod-mast-cars.db")); try tt.expect(std.mem.endsWith(u8, d.outz, "yt-vide-seoz" ++ sep ++ "data" ++ sep ++ "yt-vide-seoz-cars.db")); }
test "args: flags, show code, refused" { const a = try ta.argsRead(&.{ "show", "C_1", "--nich", "cars" }); try tt.expectEqualStrings("C_1", a.code); try eq(true, (try ta.argsRead(&.{ "runz", "--live" })).live); try eq(@as(?u32, 5), (try ta.argsRead(&.{ "list", "--max", "5" })).maxz); for ([_][]const []const u8{ &.{ "runz", "--nich" }, &.{ "runz", "--x" }, &.{ "runz", "y" }, &.{ "show", "a", "b" }, &.{ "list", "--max", "0" }, &.{ "runz", "--live", "--dry-run" } }) |argv| try tt.expectError(error.BadUsage, ta.argsRead(argv)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
