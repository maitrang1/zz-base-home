// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for er-erro-type: exit code per class, message per error
// Flo: error value > exitCode and mesg > assert
// I/O: none
// Run: zig build test -Dfile=er-erro-type-test.zig
// ===================================================================
const std = @import("std"); const erro = @import("er-erro-type.zig");
test "exit codes by class" { try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadUsage)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadMove)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.Frozen)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.NotReady)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadCamp)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadDate)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadNumb)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.Locked)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.FileClash)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.OutbClash)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.NotFound)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.SqliStep)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.OutOfMemory)); }
test "every domain error has its own what, why and fix" { inline for (@typeInfo(erro.Erro).error_set.error_names.?) |nmzz| { const err3 = @field(anyerror, nmzz); const mszz = erro.mesg(err3); try std.testing.expect(mszz.what.len > 0 and mszz.whyz.len > 0 and mszz.fixz.len > 0); try std.testing.expect(!std.mem.eql(u8, mszz.what, "failed")); } }
test "unknown errors fall back to the error name" { const mszz = erro.mesg(error.OutOfMemory); try std.testing.expectEqualStrings("failed", mszz.what); try std.testing.expectEqualStrings("OutOfMemory", mszz.whyz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
