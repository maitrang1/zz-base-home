// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the settings and args: defaults, the shipped file, unknown key, ranges; args good and bad
// Flo: confPars / argsRead cases
// I/O: aa-conf-main.json (read-only)
// Run: zig build test -Dfile=cf-conf-load-test.zig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const targ = @import("ct-ctrl-args.zig"); const tt = std.testing;
test "settings" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const dflt = try cfgz.confPars(aa, "{}"); try tt.expectEqual(@as(u32, 10), dflt.dbnc_mins); const byte = try std.Io.Dir.cwd().readFileAlloc(tt.io, "aa-conf-main.json", aa, .limited(65536)); _ = try cfgz.confPars(aa, byte);
for ([_][]const u8{ "{\"zzzz\":1}", "{\"utcz_mins\":-800}", "{\"dbnc_mins\":2000}", "{\"quie_from\":24}", "{\"quie_toto\":30}", "{\"list_maxz\":0}", "{\"hb_dbzz_wind\":\"\"}", "{\"esca_mins\":\"x\"}", "nope" }) |bad| try tt.expectError(error.BadConfig, cfgz.confPars(aa, bad)); }
test "args" { const show = try targ.argsRead(&.{ "show", "12", "--json" }); try tt.expectEqual(@as(i64, 12), show.iden); const list = try targ.argsRead(&.{ "list", "--stat", "open", "--max", "5" }); try tt.expectEqualStrings("open", list.stat); try tt.expect((try targ.argsRead(&.{ "runz", "--live" })).live);
for ([_][]const []const u8{ &.{ "show", "x" }, &.{ "show", "0" }, &.{ "show", "1", "2" }, &.{ "list", "--stat", "redz" }, &.{ "list", "--max", "0" }, &.{ "runz", "--live", "--dry-run" }, &.{ "runz", "--zzzz" } }) |argv| try tt.expectError(error.BadUsage, targ.argsRead(argv)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
