// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for er-erro-type: exit classes and message completeness
// Flo: every domain error has an exit code and a 3-part message
// I/O: none
// Run: zig build test -Dfile=er-erro-type-test.zig
// ===================================================================
const std = @import("std"); const erro = @import("er-erro-type.zig");
test "exit codes by class: usage 2, every refusal 4, the rest 1" { const usag = [_]anyerror{ error.BadUsage, error.BadConfig, error.BadBody }; for (usag) |err3| try std.testing.expectEqual(@as(u8, 2), erro.exitCode(err3)); const bloc = [_]anyerror{ error.NoKind, error.TooBig, error.NoAsk, error.Pending, error.Denied, error.Expired, error.Changed, error.Used, error.Done, error.NotAppr, error.SelfAppr, error.WrongFrom, error.KeyClash, error.LedgerBad, error.Locked }; for (bloc) |err3| try std.testing.expectEqual(@as(u8, 4), erro.exitCode(err3)); try std.testing.expectEqual(@as(u8, 1), erro.exitCode(error.OutOfMemory)); }
test "every domain error has its own what, why and fix" { inline for (@typeInfo(erro.Erro).error_set.error_names.?) |nmzz| { const err3 = @field(anyerror, nmzz); const mszz = erro.mesg(err3); try std.testing.expect(mszz.what.len > 0 and mszz.whyz.len > 0 and mszz.fixz.len > 0); try std.testing.expect(!std.mem.eql(u8, mszz.what, "failed")); } }
test "every not-approved refusal tells the job not to act" { const hit = [_]anyerror{ error.Pending, error.Denied, error.Expired, error.Changed }; for (hit) |err3| try std.testing.expect(std.mem.indexOf(u8, erro.mesg(err3).fixz, "do not act") != null); }
test "unknown errors fall back to the error name" { const mszz = erro.mesg(error.OutOfMemory); try std.testing.expectEqualStrings("failed", mszz.what); try std.testing.expectEqualStrings("OutOfMemory", mszz.whyz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
