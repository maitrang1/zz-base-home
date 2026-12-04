// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the command-line parser
// Flo: words > flags with values > switches > usage errors
// I/O: ct-ctrl-args.zig pure functions
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig"); const eq = std.testing.expectEqual; const eqs = std.testing.expectEqualStrings;
test "command, switches and flags with values" { const args = try targ.argsRead(&.{ "build", "--live", "--json", "--core", "--out", "o", "--date", "2026-12-03", "--slug", "s", "--lang", "vi", "--conf", "c.json" }); try eqs("build", args.cmdz); try std.testing.expect(args.live and args.json and args.core and !args.dryz); try eqs("o", args.outz); try eqs("2026-12-03", args.datz); try eqs("s", args.slug); try eqs("vi", args.lang); try eqs("c.json", args.conf); }
test "empty argv is fine; help flags; usage errors" { const none = try targ.argsRead(&.{}); try eq(@as(usize, 0), none.cmdz.len); try std.testing.expect((try targ.argsRead(&.{"-h"})).helz); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{"--bogus"})); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "build", "--out" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "build", "two", "three" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "build", "--live", "--dry-run" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "serve", "--port", "70000" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "serve", "--max-req", "x" })); }
test "post and serve words and flags" { const post = try targ.argsRead(&.{ "post", "new", "--slug", "a-b", "--title", "A B", "--live" }); try eqs("post", post.cmdz); try eqs("new", post.acti); try eqs("A B", post.titl); try std.testing.expect(post.live); const srv = try targ.argsRead(&.{ "serve", "--port", "4100", "--max-req", "3" }); try eq(@as(u16, 4100), srv.port); try eq(@as(u32, 3), srv.maxr); try eq(@as(u16, 4100), (try targ.argsRead(&.{"serve"})).port); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
