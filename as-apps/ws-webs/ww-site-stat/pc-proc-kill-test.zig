// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for pc-proc-kill.zig
// Flo: alias every decl of the source > run its tests
// I/O: pc-proc-kill.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("pc-proc-kill.zig");
const builtin = zsrc.builtin;
const W = zsrc.W;
const CF = zsrc.CF;
const selfPid = zsrc.selfPid;
const alive = zsrc.alive;
test "this process is alive; a made-up id is not" {
try std.testing.expect(alive(selfPid()));
try std.testing.expect(!alive(4_000_000_000));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
