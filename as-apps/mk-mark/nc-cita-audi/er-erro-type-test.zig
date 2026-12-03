// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for exit codes and messages
// Flo: each error maps to the right exit code > every typed error has a full 3-part message
// I/O: er-erro-type.zig only
// Run: zig build test -Dfile=er-erro-type-test.zig
// ===================================================================
const std = @import("std"); const erro = @import("er-erro-type.zig");
test "exit codes follow the contract: 2 usage, 3 finding, 4 blocked, 1 the rest" { for ([_]anyerror{ error.BadUsage, error.BadConfig, error.BadDayz, error.NoKeyz }) |err3| try std.testing.expectEqual(@as(u8, 2), erro.exitCode(err3)); try std.testing.expectEqual(@as(u8, 3), erro.exitCode(error.BadHour)); for ([_]anyerror{ error.Locked, error.NeedSecr, error.NoSettl }) |err3| try std.testing.expectEqual(@as(u8, 4), erro.exitCode(err3)); for ([_]anyerror{ error.Unauth, error.Denied, error.Timeout, error.BadLedg, error.OutOfMemory, error.FileNotFound }) |err3| try std.testing.expectEqual(@as(u8, 1), erro.exitCode(err3)); }
test "every typed error has what, why and fix" { inline for (@typeInfo(erro.Erro).error_set.error_names.?) |nam| { const mesg = erro.mesg(@field(erro.Erro, nam)); try std.testing.expect(mesg.what.len > 0 and mesg.whyz.len > 0 and mesg.fixz.len > 0); } }
test "an unknown error still names itself" { const mesg = erro.mesg(error.SomethingNew); try std.testing.expectEqualStrings("SomethingNew", mesg.whyz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
