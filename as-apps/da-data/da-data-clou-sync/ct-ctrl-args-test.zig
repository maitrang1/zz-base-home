// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the command line parser
// Flo: command and sub-words > flags in any order > missing values > unknown flags
// I/O: ct-ctrl-args.zig on argv slices
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "no words means help" { try std.testing.expectEqualStrings("help", (try targ.parse(&.{})).cmd); }
test "key init and key restore take sub-word and argument" { const one = try targ.parse(&.{ "key", "init" }); try std.testing.expectEqualStrings("key", one.cmd); try std.testing.expectEqualStrings("init", one.sub); const two = try targ.parse(&.{ "key", "restore", "ABC-DEF" }); try std.testing.expectEqualStrings("ABC-DEF", two.argz); }
test "sync is dry-run unless --live is given" { try std.testing.expect(!(try targ.parse(&.{"sync"})).live); try std.testing.expect((try targ.parse(&.{ "sync", "--live" })).live); }
test "flags in any position, values kept" { const args = try targ.parse(&.{ "--json", "export", "--from", "a", "--to", "b", "--vend", "oned", "--conf", "c.json", "--yes" }); try std.testing.expectEqualStrings("export", args.cmd); try std.testing.expectEqualStrings("a", args.from); try std.testing.expectEqualStrings("b", args.to); try std.testing.expectEqualStrings("oned", args.vend); try std.testing.expectEqualStrings("c.json", args.conf); try std.testing.expect(args.json and args.yes); }
test "a flag missing its value is a usage error" { inline for (.{ "--from", "--to", "--vend", "--conf" }) |flag| try std.testing.expectError(error.BadUsage, targ.parse(&.{ "export", flag })); }
test "unknown flag and a fourth word are usage errors" { try std.testing.expectError(error.BadUsage, targ.parse(&.{ "sync", "--force" })); try std.testing.expectError(error.BadUsage, targ.parse(&.{ "key", "restore", "a", "b" })); }
test "help flag wins from any position" { try std.testing.expectEqualStrings("help", (try targ.parse(&.{"-h"})).cmd); try std.testing.expectEqualStrings("help", (try targ.parse(&.{ "sync", "--help" })).cmd); try std.testing.expectEqualStrings("help", (try targ.parse(&.{ "--help", "sync" })).cmd); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
