// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for er-erro-type: every error has an exit code and a message
// Flo: walk the error set > assert code band and non-empty what/why/fix
// I/O: none (pure)
// Run: zig build test -Dfile=er-erro-type-test.zig
// ===================================================================
const std = @import("std"); const erro = @import("er-erro-type.zig"); const eq = std.testing.expectEqual;
test "exit code bands" { try eq(@as(u8, 2), erro.exitCode(error.BadUsage)); try eq(@as(u8, 2), erro.exitCode(error.BadStat)); try eq(@as(u8, 2), erro.exitCode(error.BadUrlz)); try eq(@as(u8, 3), erro.exitCode(error.NotFound)); try eq(@as(u8, 4), erro.exitCode(error.Clash)); try eq(@as(u8, 4), erro.exitCode(error.CodeUsed)); try eq(@as(u8, 4), erro.exitCode(error.Locked)); try eq(@as(u8, 4), erro.exitCode(error.FileClash)); try eq(@as(u8, 1), erro.exitCode(error.SqliStep)); try eq(@as(u8, 1), erro.exitCode(error.OutOfMemory)); }
test "every typed error has what, why and fix" { inline for (@typeInfo(erro.Erro).error_set.error_names.?) |name| { const mesg = erro.mesg(@field(anyerror, name)); try std.testing.expect(mesg.what.len > 0 and mesg.whyz.len > 0 and mesg.fixz.len > 0); } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
