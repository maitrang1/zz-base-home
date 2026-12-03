// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for er-erro-type: exit codes and message text
// Flo: error value > exit code and 3-part message
// I/O: error values (tests) > pass or fail
// Run: zig build test -Dfile=er-erro-type-test.zig
// ===================================================================
const std = @import("std"); const erro = @import("er-erro-type.zig");
test "exit codes by class" { try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadUsage)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadCode)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadPctz)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadKind)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadRefz)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.Taken)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.Dupl)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.Retd)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.Locked)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.FileClash)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.OutbClash)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.NotFound)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.SqliStep)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.OutOfMemory)); }
test "every domain error has its own what, why and fix" { inline for (@typeInfo(erro.Erro).error_set.error_names.?) |nmzz| { const err3 = @field(anyerror, nmzz); const mszz = erro.mesg(err3); try std.testing.expect(mszz.what.len > 0 and mszz.whyz.len > 0 and mszz.fixz.len > 0); try std.testing.expect(!std.mem.eql(u8, mszz.what, "failed")); } }
test "unknown errors fall back to the error name" { const mszz = erro.mesg(error.OutOfMemory); try std.testing.expectEqualStrings("failed", mszz.what); try std.testing.expectEqualStrings("OutOfMemory", mszz.whyz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
