// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for er-erro-type: exit classes and message completeness
// Flo: every domain error has an exit code and a 3-part message
// I/O: none
// Run: zig build test -Dfile=er-erro-type-test.zig
// ===================================================================
const std = @import("std"); const erro = @import("er-erro-type.zig");
test "exit codes by class" { const usag = [_]anyerror{ error.BadUsage, error.BadConfig, error.BadBody }; for (usag) |err3| try std.testing.expectEqual(@as(u8, 2), erro.exitCode(err3)); const bloc = [_]anyerror{ error.NoSrc, error.TooBig, error.NoKey, error.BadSign, error.BadTime, error.Stale, error.BadId, error.LedgerBad, error.Locked }; for (bloc) |err3| try std.testing.expectEqual(@as(u8, 4), erro.exitCode(err3)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.NoRow)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.OutOfMemory)); }
test "every domain error has its own what, why and fix" { inline for (@typeInfo(erro.Erro).error_set.error_names.?) |nmzz| { const err3 = @field(anyerror, nmzz); const mszz = erro.mesg(err3); try std.testing.expect(mszz.what.len > 0 and mszz.whyz.len > 0 and mszz.fixz.len > 0); try std.testing.expect(!std.mem.eql(u8, mszz.what, "failed")); } }
test "refusals name their HTTP answer in the message" { const hit = [_]anyerror{ error.NoSrc, error.TooBig, error.NoKey, error.BadSign, error.BadTime, error.Stale, error.BadId, error.LedgerBad, error.Locked }; for (hit) |err3| try std.testing.expect(std.mem.indexOf(u8, erro.mesg(err3).whyz, "HTTP ") != null); }
test "unknown errors fall back to the error name" { const mszz = erro.mesg(error.OutOfMemory); try std.testing.expectEqualStrings("failed", mszz.what); try std.testing.expectEqualStrings("OutOfMemory", mszz.whyz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
