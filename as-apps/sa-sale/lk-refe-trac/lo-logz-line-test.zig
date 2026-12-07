// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the 2-line log formatter
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
test "lineTwo always 2 lines, clips control chars" { var buff: [640]u8 = undefined; const outp = logz.lineTwo(&buff, "mod", .erro, 1796000000000, "aaaaaaaa", "what\nhap", "why\tzzz", "fix it"); var cntz: usize = 0; for (outp) |chrz| { if (chrz == '\n') cntz += 1; } try std.testing.expectEqual(@as(usize, 2), cntz); try std.testing.expect(std.mem.indexOf(u8, outp, "what hap") != null); }
test "lineTwo clips over-long text within max" { var buff: [640]u8 = undefined; var long: [500]u8 = undefined; @memset(&long, 'x'); const outp = logz.lineTwo(&buff, "mod", .warn, 1796000000000, "bbbbbbbb", &long, "", ""); try std.testing.expect(outp.len < buff.len); try std.testing.expect(outp[outp.len - 1] == '\n'); }
test "lineTwo too-small buffer returns empty" { var buff: [10]u8 = undefined; const outp = logz.lineTwo(&buff, "mod", .info, 0, "cccccccc", "x", "", ""); try std.testing.expectEqual(@as(usize, 0), outp.len); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
