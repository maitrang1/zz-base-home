// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for er-erro-type: exit codes, messages for every error
// Flo: walk the error set > assert exit class and a what-why-fix message
// I/O: error names (comptime) > pass or fail
// Run: zig build test -Dfile=er-erro-type-test.zig
// ===================================================================
const std = @import("std"); const erro = @import("er-erro-type.zig");
test "exit codes by class" { try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadUsage)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadEmail)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.NeedVer)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadRowz)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadLogz)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.Exists)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.Stale)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.Deleted)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.Locked)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.FileClash)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.KeyClash)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.FoldFull)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.NotFound)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.SqliExec)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.OutOfMemory)); }
test "every domain error has its own what, why and fix" { inline for (@typeInfo(erro.Erro).error_set.error_names.?) |nmzz| { const err3 = @field(anyerror, nmzz); const mszz = erro.mesg(err3); try std.testing.expect(mszz.what.len > 0 and mszz.whyz.len > 0 and mszz.fixz.len > 0); if (!std.mem.startsWith(u8, nmzz, "Sqli")) try std.testing.expect(!std.mem.eql(u8, mszz.what, "failed")); } }
test "unknown errors fall back to the error name" { const mszz = erro.mesg(error.OutOfMemory); try std.testing.expectEqualStrings("failed", mszz.what); try std.testing.expectEqualStrings("OutOfMemory", mszz.whyz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
