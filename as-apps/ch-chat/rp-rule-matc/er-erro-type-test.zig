// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for er-erro-type: exit codes and messages for every error
// Flo: map each error > assert exit code class > assert a specific what-why-fix message
// I/O: none
// Run: zig build test -Dfile=er-erro-type-test.zig
// ===================================================================
const std = @import("std"); const erro = @import("er-erro-type.zig");
test "usage class exits 2" { inline for ([_]anyerror{ error.BadUsage, error.BadConfig, error.BadRulz, error.BadChan, error.BadIntn, error.BadKwdz, error.BadPrio, error.BadBody, error.BadRepl, error.BadStat, error.BadEvid, error.BadCidz, error.BadName, error.BadMsgz, error.BadTimz }) |one| try std.testing.expectEqual(@as(u8, 2), erro.exitCode(one)); }
test "blocked class exits 4" { inline for ([_]anyerror{ error.Clash, error.Locked, error.FileClash }) |one| try std.testing.expectEqual(@as(u8, 4), erro.exitCode(one)); }
test "everything else exits 1" { inline for ([_]anyerror{ error.NotFound, error.SqliOpen, error.SqliExec, error.SqliPrep, error.SqliBind, error.SqliStep, error.OutOfMemory, error.FileNotFound }) |one| try std.testing.expectEqual(@as(u8, 1), erro.exitCode(one)); }
test "every named error has its own what, why and fix (only low-level ones share the fallback)" { inline for (@typeInfo(erro.Erro).error_set.error_names.?) |nmzz| { const one = @field(erro.Erro, nmzz); const mesg = erro.mesg(one); try std.testing.expect(mesg.what.len > 0 and mesg.whyz.len > 0 and mesg.fixz.len > 0); if (!std.mem.startsWith(u8, nmzz, "Sqli")) try std.testing.expect(!std.mem.eql(u8, mesg.what, "failed")); } }
test "the fallback names the raw error" { const mesg = erro.mesg(error.FileNotFound); try std.testing.expectEqualStrings("failed", mesg.what); try std.testing.expectEqualStrings("FileNotFound", mesg.whyz); }
test "usage helper returns BadUsage" { try std.testing.expectEqual(error.BadUsage, erro.usag("what", "toke")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
