// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the command line: flags anywhere, show id, spec verb + word, --live / --dry-run / --max, bad words
// Flo: argv list > argsRead > Args or BadUsage
// I/O: none (pure)
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
const tt = std.testing;
test "flags in any order; --live and --dry-run parse, together = usage" { const args = try targ.argsRead(&.{ "--json", "chek", "--nich", "cars" }); try tt.expectEqualStrings("chek", args.cmdz); try tt.expect(args.json); try tt.expectEqualStrings("cars", args.nich); try tt.expect((try targ.argsRead(&.{ "tmpl", "--live" })).live); try tt.expect((try targ.argsRead(&.{ "--dry-run", "tmpl" })).dryz); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "tmpl", "--live", "--dry-run" })); }
test "show takes one item id; a bad id, a second word, an unknown flag, a bad niche = usage" { const args = try targ.argsRead(&.{ "show", "old-00000038", "--nich", "cars" }); try tt.expectEqualStrings("old-00000038", args.iden); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "show", "Old_38" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "show", "old-1", "old-2" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "tmpl", "a" }));
try tt.expectError(error.BadUsage, targ.argsRead(&.{ "stat", "--bogus" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "stat", "--nich", "Car" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "stat", "--conf" })); try tt.expect(targ.idenOk("old-sha-0123abcd")); try tt.expect(!targ.idenOk("")); }
test "spec takes a verb; load and show take one word; others take none" { const one = try targ.argsRead(&.{ "spec", "load", "a b.json", "--nich", "cars", "--live" }); try tt.expectEqualStrings("load", one.verb); try tt.expectEqualStrings("a b.json", one.word); try tt.expect(one.live); const two = try targ.argsRead(&.{ "spec", "show", "mazda|cx5|base|2023" }); try tt.expectEqualStrings("mazda|cx5|base|2023", two.word);
try tt.expectError(error.BadUsage, targ.argsRead(&.{ "spec", "drop" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "spec", "sync", "x" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "spec", "load", "a", "b" })); }
test "--max needs 1-1000" { try tt.expectEqual(@as(u32, 3), (try targ.argsRead(&.{ "spec", "find", "--max", "3" })).maxz); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "spec", "find", "--max", "0" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "spec", "find", "--max", "1001" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "spec", "find", "--max", "x" })); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "spec", "find", "--max" })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
