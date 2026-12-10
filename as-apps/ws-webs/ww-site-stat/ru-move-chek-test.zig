// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ru-move-chek.zig
// Flo: alias every decl of the source > run its tests
// I/O: ru-move-chek.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ru-move-chek.zig");
const ctxm = zsrc.ctxm;
const out = zsrc.out;
const sc = zsrc.sc;
const sr = zsrc.sr;
const jl = zsrc.jl;
const sm = zsrc.sm;
const hc = zsrc.hc;
const stb = zsrc.stb;
const bc = zsrc.bc;
const CF = zsrc.CF;
const Verdict = zsrc.Verdict;
const judge = zsrc.judge;
const run = zsrc.run;
test "one hop with the query kept is the only good answer" {
const want = "https://new.com/x/?cm=1";
try std.testing.expect(judge(301, want, want, 200).ok);
try std.testing.expect(judge(308, want, want, 200).ok);
try std.testing.expect(!judge(302, want, want, 200).ok);
try std.testing.expect(!judge(301, "https://new.com/x/", want, 200).ok);
try std.testing.expect(!judge(301, want, want, 301).ok);
try std.testing.expect(!judge(200, "", want, 0).ok);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
