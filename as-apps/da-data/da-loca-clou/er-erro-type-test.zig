// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for error mapping and the exit code table
// Flo: each typed error > exit code + what/why/fix > job counts > exit code
// I/O: er-erro-type.zig + ct-exit-code.zig
// ===================================================================
const std = @import("std"); const erro = @import("er-erro-type.zig"); const ext = @import("ct-exit-code.zig");
test "usage and config errors exit 2" { try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadUsage)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadConfig)); }
test "needs-a-human and hard-stop errors exit 4" { inline for (.{ error.NoKey, error.KeyExists, error.NoClient, error.NoToken, error.Denied, error.QuotaFull, error.AuthWait, error.HandTask }) |err| try std.testing.expectEqual(@as(u8, 4), erro.exitCode(err)); }
test "finding errors exit 3, anything else exits 1" { inline for (.{ error.TooBig, error.Corrupt, error.BadSegment, error.NoSource }) |err| try std.testing.expectEqual(@as(u8, 3), erro.exitCode(err)); inline for (.{ error.Timeout, error.Server, error.Throttle, error.HttpFail, error.BadReply }) |err| try std.testing.expectEqual(@as(u8, 1), erro.exitCode(err)); }
test "every typed error has what, why and fix" { inline for (@typeInfo(erro.Erro).error_set.error_names.?) |nm| { const msg = erro.mesgAny(@field(erro.Erro, nm)); try std.testing.expect(msg.what.len > 0); try std.testing.expect(msg.whyz.len > 0); try std.testing.expect(msg.fixz.len > 0); } }
test "unknown errors keep their name as the why" { try std.testing.expectEqualStrings("OutOfMemory", erro.mesgAny(error.OutOfMemory).whyz); }
test "job code ladder" { try std.testing.expectEqual(@as(u8, 4), ext.jobCode(5, 0, 0, 1, false)); try std.testing.expectEqual(@as(u8, 4), ext.jobCode(5, 0, 0, 0, true)); try std.testing.expectEqual(@as(u8, 1), ext.jobCode(0, 2, 0, 0, false)); try std.testing.expectEqual(@as(u8, 3), ext.jobCode(1, 1, 0, 0, false)); try std.testing.expectEqual(@as(u8, 3), ext.jobCode(1, 0, 1, 0, false)); try std.testing.expectEqual(@as(u8, 0), ext.jobCode(3, 0, 0, 0, false)); try std.testing.expectEqual(@as(u8, 0), ext.jobCode(0, 0, 0, 0, false)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
