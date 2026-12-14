// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Exe entry: start log trace, run command, exit code
// Flo: logz.begin > ct-ctrl-main runzMain > exit code (error > what/why/fix line)
// I/O: process init > exit code 0/1/2/4
// Run: zig-out/bin/fb-face-post status --json
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const erro = @import("er-erro-type.zig"); const ctrl = @import("ct-ctrl-main.zig");
pub fn main(init: std.process.Init) void { logz.begin(init.io); const code: u8 = ctrl.runzMain(init) catch |err3| blkz: { const mesg = erro.mesg(err3); logz.logz("main", .erro, mesg.what, mesg.whyz, mesg.fixz); break :blkz erro.exitCode(err3); }; std.process.exit(code); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
