// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for error exit codes and messages
// Flo: usage 2 > findings 3 > blocked 4 > rest 1 > every typed error has a real message
// I/O: er-erro-type.zig (pure)
// ===================================================================
const std = @import("std"); const erro = @import("er-erro-type.zig");
test "exit code per error class" { try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadUsage)); try std.testing.expectEqual(@as(u8, 2), erro.exitCode(error.BadConfig)); try std.testing.expectEqual(@as(u8, 3), erro.exitCode(error.NoSource)); try std.testing.expectEqual(@as(u8, 3), erro.exitCode(error.NotFound)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.NoToken)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.Locked)); try std.testing.expectEqual(@as(u8, 4), erro.exitCode(error.QuotaFull)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.Server)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.TooDeep)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.Inherited)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.OutOfMemory)); }
test "every typed error has what, why and fix; unknown errors fall back" { inline for (@typeInfo(erro.Erro).error_set.error_names.?) |name| { const err = @field(anyerror, name); const msg = erro.mesgAny(err); try std.testing.expect(msg.what.len > 0 and msg.whyz.len > 0 and msg.fixz.len > 0); } const msg = erro.mesgAny(error.Whatever); try std.testing.expectEqualStrings("failed", msg.what); try std.testing.expectEqualStrings("Whatever", msg.whyz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
