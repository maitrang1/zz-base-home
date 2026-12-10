// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for settings and args: defaults pass, custom profile read, every bad profile refused; flags and refused words
// Flo: JSON text > confPars > Conf or BadConfig; argv > argsRead
// I/O: in-memory text only
// Run: zig build test -Dfile=cf-conf-load-test.zig
// ===================================================================
const std = @import("std"); const cf = @import("cf-conf-load.zig"); const ta = @import("ct-ctrl-args.zig");
const tt = std.testing; const eq = tt.expectEqual;
fn bad(text: []const u8) !void { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); try tt.expectError(error.BadConfig, cf.confPars(ar.allocator(), text)); }
test "defaults pass; custom profile read" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); try cf.confChek(.{}); try eq(true, cf.profOf(.{}, "copy-json") != null); try eq(@as(?cf.Prof, null), cf.profOf(.{}, "none")); const c = try cf.confPars(ar.allocator(), "{\"prof_list\":[{\"name\":\"a-1\",\"kind\":\"json\",\"keys\":[{\"name\":\"k\",\"type\":\"list\"}]}]}"); try tt.expectEqualStrings("list", c.prof_list[0].keys[0].type); try eq(@as(usize, 16), c.junk_list.len); }
test "refused profiles and values" { try bad("{\"what\":1}"); try bad("{\"prof_list\":[]}"); try bad("{\"prof_list\":[{\"name\":\"A\"}]}"); try bad("{\"prof_list\":[{\"name\":\"a\",\"kind\":\"xml\"}]}"); try bad("{\"prof_list\":[{\"name\":\"a\",\"minz\":5,\"maxz\":4}]}"); try bad("{\"prof_list\":[{\"name\":\"a\",\"kind\":\"json\"}]}"); try bad("{\"prof_list\":[{\"name\":\"a\",\"keys\":[{\"name\":\"k\"}]}]}");
try bad("{\"prof_list\":[{\"name\":\"a\",\"kind\":\"json\",\"keys\":[{\"name\":\"k\",\"type\":\"num\"}]}]}"); try bad("{\"prof_list\":[{\"name\":\"a\",\"kind\":\"json\",\"keys\":[{\"name\":\"k\"},{\"name\":\"k\"}]}]}"); try bad("{\"prof_list\":[{\"name\":\"a\"},{\"name\":\"a\"}]}"); try bad("{\"prof_list\":[{\"name\":\"a\",\"bann_list\":[\"\"]}]}"); try bad("{\"junk_list\":[\"\"]}"); try bad("{\"text_maxz_kb\":0}"); }
test "args" { const a = try ta.argsRead(&.{ "chek", "--prof", "p", "--text", "", "--json" }); try tt.expectEqualStrings("", a.text.?); try eq(true, a.json); try tt.expectEqualStrings("-", (try ta.argsRead(&.{ "chek", "--file", "-" })).file); for ([_][]const []const u8{ &.{ "chek", "--prof" }, &.{ "chek", "--x" }, &.{ "chek", "y" }, &.{ "chek", "--text", "a", "--file", "f" } }) |argv| try tt.expectError(error.BadUsage, ta.argsRead(argv)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
