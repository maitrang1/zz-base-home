// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Run one allowlisted job
// Flo: empty argv = built-in log job (proves the chain) > else spawn the fixed argv (no shell, no user text) with a time limit > stdout then stderr, cut to the output cap
// I/O: JobDef + output cap > Outz (code 0 = ok · -1 spawn failed · -2 killed · -3 timeout); out is arena owned
// ===================================================================
const std = @import("std");
const cfgz = @import("cf-conf-load.zig");
pub const Outz = struct { code: i32, out: []const u8 };
pub fn nowzMsec(iozz: std.Io) i64 { return std.Io.Clock.real.now(iozz).toMilliseconds(); }
fn failOutz(allo: std.mem.Allocator, code: i32, text: []const u8) Outz { return .{ .code = code, .out = allo.dupe(u8, text) catch "" }; }
pub fn jobRun(allo: std.mem.Allocator, iozz: std.Io, job: cfgz.JobDef, outp_maxz: usize) Outz { if (job.argv.len == 0) return .{ .code = 0, .out = std.fmt.allocPrint(allo, "ok {s} at {d}", .{ job.name, nowzMsec(iozz) }) catch "ok" }; const res = std.process.run(allo, iozz, .{ .argv = job.argv, .stdout_limit = .limited(outp_maxz), .stderr_limit = .limited(outp_maxz), .timeout = .{ .duration = .{ .raw = .fromMilliseconds(@as(i64, job.time_seco) * 1000), .clock = .awake } } }) catch |erro| { if (erro == error.Timeout) return failOutz(allo, -3, "timeout"); return failOutz(allo, -1, @errorName(erro)); }; const both = std.mem.concat(allo, u8, &.{ res.stdout, res.stderr }) catch res.stdout; const cutz = both[0..@min(both.len, outp_maxz)]; return switch (res.term) { .exited => |cod| .{ .code = cod, .out = cutz }, else => .{ .code = -2, .out = cutz } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
