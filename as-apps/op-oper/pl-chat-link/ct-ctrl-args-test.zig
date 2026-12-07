// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: flags, numbers, usage errors
// Flo: argv slices > argsRead > assert fields or BadUsage
// I/O: none (pure)
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
const ee = std.testing.expectError; const es = std.testing.expectEqualStrings; const eq = std.testing.expectEqual;
test "every value flag lands in its field" { const args = try targ.argsRead(&.{ "even", "--evid", "e", "--kind", "ask", "--ord", "SO-1", "--chan", "zalo", "--cid", "u1", "--desc", "d", "--url", "https://x", "--file", "f", "--stat", "want", "--amnt", "150000", "--code", "77", "--expi", "1796000060000", "--at", "1796000000000", "--after", "7", "--limit", "9", "--live", "--json", "--conf", "x.json" }); try es("even", args.cmdz); try es("e", args.evid.?); try es("ask", args.kind.?); try es("SO-1", args.ordr.?); try es("zalo", args.chan.?); try es("u1", args.cidz.?); try es("d", args.desc.?); try es("https://x", args.urlz.?); try es("f", args.file.?); try es("want", args.stat.?); try eq(@as(i64, 150000), args.amnt.?); try eq(@as(i64, 77), args.code.?); try eq(@as(i64, 1796000060000), args.expi.?); try eq(@as(i64, 1796000000000), args.atzz.?); try eq(@as(i64, 7), args.afte); try eq(@as(u32, 9), args.limz.?); try std.testing.expect(args.live and args.json); try es("x.json", args.conf); }
test "an empty value is kept as given (so --ord \"\" is checked, not dropped)" { const args = try targ.argsRead(&.{ "even", "--ord", "" }); try es("", args.ordr.?); }
test "unknown flag, missing value, second word, flag twice, bad or negative number, dry+live are usage errors" { try ee(error.BadUsage, targ.argsRead(&.{ "stat", "--bogus" })); try ee(error.BadUsage, targ.argsRead(&.{ "even", "--evid" })); try ee(error.BadUsage, targ.argsRead(&.{ "stat", "extra" })); try ee(error.BadUsage, targ.argsRead(&.{ "even", "--ord", "a", "--ord", "b" })); try ee(error.BadUsage, targ.argsRead(&.{ "even", "--amnt", "1", "--amnt", "2" })); try ee(error.BadUsage, targ.argsRead(&.{ "even", "--amnt", "1.5" })); try ee(error.BadUsage, targ.argsRead(&.{ "even", "--amnt", "-5" })); try ee(error.BadUsage, targ.argsRead(&.{ "even", "--code", "x" })); try ee(error.BadUsage, targ.argsRead(&.{ "outb", "--limit", "-1" })); try ee(error.BadUsage, targ.argsRead(&.{ "even", "--at", "-5" })); try ee(error.BadUsage, targ.argsRead(&.{ "even", "--dry-run", "--live" })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
