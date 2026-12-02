// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for error mapping and the exit code job table
// Flo: each typed error > exit code and non-empty what/why/fix > job counts > exit code
// I/O: er-erro-type.zig + ct-exit-code.zig
// ===================================================================
const std = @import("std"); const erro = @import("er-erro-type.zig"); const ext = @import("ct-exit-code.zig");
test "usage and config errors exit 2" { try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadUsage)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadConfig)); }
test "needs-a-human errors exit 4" { inline for (.{ error.NoConsent, error.NeedLogin, error.Halted, error.Busy, error.HandTask }) |err| try std.testing.expectEqual(@as(u8, 4), erro.exitCode(err)); }
test "finding errors exit 3, anything else exits 1" { try std.testing.expectEqual(@as(u8, 3), erro.exitCode(error.NoBridge)); try std.testing.expectEqual(@as(u8, 3), erro.exitCode(error.BadRecord)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.Timeout)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.OutOfMemory)); }
test "every typed error has a message with what, why and fix" { inline for (@typeInfo(erro.Erro).error_set.error_names.?) |nm| { const err = @field(erro.Erro, nm); const msg = erro.mesgAny(err); try std.testing.expect(msg.what.len > 0); try std.testing.expect(msg.whyz.len > 0); try std.testing.expect(msg.fixz.len > 0); } }
test "unknown errors still say what failed and keep their name" { const msg = erro.mesgAny(error.OutOfMemory); try std.testing.expectEqualStrings("OutOfMemory", msg.whyz); }
test "job code ladder: halt and blocked first, then fail, then finding, else ok" { try std.testing.expectEqual(@as(u8, 4), ext.jobCode(5, 0, 0, 0, true)); try std.testing.expectEqual(@as(u8, 4), ext.jobCode(5, 0, 0, 1, false)); try std.testing.expectEqual(@as(u8, 1), ext.jobCode(0, 2, 0, 0, false)); try std.testing.expectEqual(@as(u8, 3), ext.jobCode(1, 1, 0, 0, false)); try std.testing.expectEqual(@as(u8, 3), ext.jobCode(1, 0, 1, 0, false)); try std.testing.expectEqual(@as(u8, 0), ext.jobCode(3, 0, 0, 0, false)); try std.testing.expectEqual(@as(u8, 0), ext.jobCode(0, 0, 0, 0, false)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
