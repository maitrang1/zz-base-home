// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for er-erro-type: every error has a fitting exit code and its own message
// Flo: walk the error set > exit code by group > message not the generic fallback
// I/O: error values (tests) > pass or fail
// Run: zig build test -Dfile=er-erro-type-test.zig
// ===================================================================
const std = @import("std"); const erro = @import("er-erro-type.zig"); const T = std.testing;
test "exit codes by group" { try T.expectEqual(@as(u8, 2), erro.exitCode(error.BadWhoz)); try T.expectEqual(@as(u8, 2), erro.exitCode(error.NoGrup)); try T.expectEqual(@as(u8, 2), erro.exitCode(error.NoItem)); try T.expectEqual(@as(u8, 2), erro.exitCode(error.BadStat)); try T.expectEqual(@as(u8, 4), erro.exitCode(error.Clash)); try T.expectEqual(@as(u8, 4), erro.exitCode(error.Locked)); try T.expectEqual(@as(u8, 4), erro.exitCode(error.ActBlock)); try T.expectEqual(@as(u8, 4), erro.exitCode(error.FileClash)); try T.expectEqual(@as(u8, 1), erro.exitCode(error.ActFail)); try T.expectEqual(@as(u8, 1), erro.exitCode(error.SqliStep)); try T.expectEqual(@as(u8, 1), erro.exitCode(error.OutOfMemory)); }
test "every app error has its own message, not the fallback" { inline for (@typeInfo(erro.Erro).error_set.error_names.?) |name| { const mesg = erro.mesg(@field(anyerror, name)); if (comptime !std.mem.startsWith(u8, name, "Sqli")) { if (std.mem.eql(u8, mesg.what, "failed")) { std.debug.print("no message for {s}\n", .{name}); return error.TestUnexpectedResult; } try T.expect(mesg.whyz.len > 0 and mesg.fixz.len > 0); } } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
