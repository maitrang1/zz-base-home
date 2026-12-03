// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Run one outside command once, with a time limit, and class what happened
// Flo: spawn argv (no shell) > wait up to the limit > class: pass (exit 0), code (other exit), nope (could not start), lost (timeout, crash)
// I/O: argv + seconds (caller) > Outc; nothing is retried here
// ===================================================================
const std = @import("std");
pub const Outc = struct { kind: enum { pass, code, nope, lost }, code: i32 = 0 };
pub fn runOnce(allo: std.mem.Allocator, iozz: std.Io, argv: []const []const u8, secs: u32) Outc { const tmo: std.Io.Timeout = .{ .duration = .{ .raw = std.Io.Duration.fromSeconds(secs), .clock = .awake } }; const res = std.process.run(allo, iozz, .{ .argv = argv, .timeout = tmo, .stdout_limit = .limited(65536), .stderr_limit = .limited(65536) }) catch |err3| { if (err3 == error.Timeout or err3 == error.StreamTooLong) return .{ .kind = .lost }; return .{ .kind = .nope }; }; return switch (res.term) { .exited => |cc| if (cc == 0) .{ .kind = .pass } else .{ .kind = .code, .code = cc }, else => .{ .kind = .lost } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
