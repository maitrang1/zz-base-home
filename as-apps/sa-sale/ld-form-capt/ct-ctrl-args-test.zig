// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: flags, switches, typos, numbers
// Flo: argv samples > parse > assert Args or BadUsage
// I/O: none (pure)
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
const ee = std.testing.expectError; const es = std.testing.expectEqualStrings;
test "every value flag lands in its field" { const args = try targ.argsRead(&.{ "capt", "--evid", "e", "--src", "form", "--tag", "t", "--name", "Ann", "--phon", "090", "--mail", "a@b.co", "--cid", "c", "--purp", "mark", "--word", "ok", "--lead", "ld_1", "--file", "f", "--at", "1796000000000", "--after", "7", "--limit", "9", "--live", "--json", "--conf", "x.json" }); try es("capt", args.cmdz); try es("e", args.evid.?); try es("form", args.srcz.?); try es("t", args.tagz.?); try es("Ann", args.name.?); try es("090", args.phon.?); try es("a@b.co", args.mail.?); try es("c", args.cidz.?); try es("mark", args.purp.?); try es("ok", args.word.?); try es("ld_1", args.leid.?); try es("f", args.file.?); try std.testing.expectEqual(@as(i64, 1796000000000), args.atzz.?); try std.testing.expectEqual(@as(i64, 7), args.afte); try std.testing.expectEqual(@as(u32, 9), args.limz.?); try std.testing.expect(args.live and args.json); try es("x.json", args.conf); }
test "an empty value is kept as given (so --phon \"\" is checked, not dropped)" { const args = try targ.argsRead(&.{ "capt", "--phon", "" }); try es("", args.phon.?); }
test "unknown flag, missing value, second word, flag twice, bad number, dry+live are usage errors" { try ee(error.BadUsage, targ.argsRead(&.{ "stat", "--bogus" })); try ee(error.BadUsage, targ.argsRead(&.{ "capt", "--evid" })); try ee(error.BadUsage, targ.argsRead(&.{ "stat", "extra" })); try ee(error.BadUsage, targ.argsRead(&.{ "capt", "--tag", "a", "--tag", "b" })); try ee(error.BadUsage, targ.argsRead(&.{ "outb", "--limit", "x" })); try ee(error.BadUsage, targ.argsRead(&.{ "outb", "--limit", "-1" })); try ee(error.BadUsage, targ.argsRead(&.{ "capt", "--at", "-5" })); try ee(error.BadUsage, targ.argsRead(&.{ "capt", "--dry-run", "--live" })); }
test "help switches and no args" { try std.testing.expect((try targ.argsRead(&.{"--help"})).helz); try std.testing.expect((try targ.argsRead(&.{"-h"})).helz); try es("", (try targ.argsRead(&.{})).cmdz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
