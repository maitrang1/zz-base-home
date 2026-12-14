// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for error codes and texts
// Flo: build inputs > call > assert
// I/O: fixed inputs (tests) > pass or fail
// Run: zig build test -Dfile=er-erro-type-test.zig
// ===================================================================
const std = @import("std"); const erro = @import("er-erro-type.zig"); const T = std.testing;
test "usage errors are 2, blocks 4, the rest 1; each has a fix" { try T.expectEqual(@as(u8, 2), erro.exitCode(error.NoPart)); try T.expectEqual(@as(u8, 4), erro.exitCode(error.Claims)); try T.expectEqual(@as(u8, 4), erro.exitCode(error.Locked)); try T.expectEqual(@as(u8, 1), erro.exitCode(error.ChekFail)); for ([_]anyerror{ error.BadUsage, error.NoList, error.OutOfMemory }) |one| try T.expect(erro.mesg(one).fixz.len > 0); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
