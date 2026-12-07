// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for exit codes and the what/why/fix message of every error
// ===================================================================
const std = @import("std"); const erro = @import("er-erro-type.zig");
test "exitCode usage group is 2" { inline for (.{ error.BadUsage, error.BadConfig, error.BadFile, error.BadRowz, error.BadEvnt, error.BadCodz, error.BadOrdz, error.BadCust, error.BadNumb, error.BadSeen, error.BadMatc }) |err3| { try std.testing.expectEqual(@as(u8, 2), erro.exitCode(err3)); } }
test "exitCode blocked group is 4" { inline for (.{ error.Retd, error.Unkn, error.Locked, error.FileClash, error.OutbClash }) |err3| { try std.testing.expectEqual(@as(u8, 4), erro.exitCode(err3)); } }
test "exitCode default is 1" { try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.SqliOpen)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.ClockBad)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.NotFound)); }
test "every Erro member has a non-empty mesg" { inline for (@typeInfo(erro.Erro).error_set.?) |item| { const err3 = @field(erro.Erro, item.name); const mszz = erro.mesg(err3); try std.testing.expect(mszz.what.len > 0); try std.testing.expect(mszz.whyz.len > 0); try std.testing.expect(mszz.fixz.len > 0); } }
test "usag logs and returns BadUsage" { try std.testing.expectError(error.BadUsage, erro.usag("bad x", "y")); }
test "unknown error falls to the generic message" { const mszz = erro.mesg(error.SomethingElse); try std.testing.expectEqualStrings("failed", mszz.what); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
