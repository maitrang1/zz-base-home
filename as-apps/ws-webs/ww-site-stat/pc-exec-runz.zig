// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Run an outside program with a time limit
// Flo: std.process.run(argv, env, timeout, output caps) > Res{ started, code, out, err, timed_out } ; FileNotFound = not installed
// I/O: io, arena, argv, timeout seconds, optional env map, optional cwd > Res
// ===================================================================
pub const std = @import("std");
pub const CF = .{ .cap = @as(usize, 1 << 20) };
pub const Res = struct { started: bool = false, code: i32 = -1, out: []const u8 = "", err: []const u8 = "", timed_out: bool = false, missing: bool = false, unsure: bool = false };
pub const PRE_SPAWN = [_][]const u8{ "FileNotFound", "AccessDenied", "PermissionDenied", "InvalidExe", "FileSystem", "NameTooLong", "NotDir", "IsDir", "BadPathName", "InvalidName", "InvalidUtf8", "InvalidWtf8", "OutOfMemory", "SystemResources", "ProcessFdQuotaExceeded", "SystemFdQuotaExceeded", "ResourceLimitReached", "InvalidBatchScriptArg", "SymLinkLoop", "FileBusy", "NoDevice" };
pub fn preSpawn(name: []const u8) bool {
for (PRE_SPAWN) |p| if (std.mem.eql(u8, p, name)) return true;
return false;
}
pub fn run(io: std.Io, a: std.mem.Allocator, argv: []const []const u8, timeout_s: u32, env: ?*const std.process.Environ.Map, cwd: []const u8) Res {
const r = std.process.run(a, io, .{
.argv = argv,
.environ_map = env,
.cwd = if (cwd.len > 0) .{ .path = cwd } else .inherit,
.stdout_limit = .limited(CF.cap),
.stderr_limit = .limited(CF.cap),
.timeout = .{ .duration = .{ .raw = .fromSeconds(timeout_s), .clock = .awake } },
}) catch |e| return switch (e) {
error.FileNotFound => .{ .missing = true },
error.Timeout => .{ .started = true, .timed_out = true },
else => if (preSpawn(@errorName(e))) .{ .err = @errorName(e) } else .{ .started = true, .unsure = true, .err = @errorName(e) },
};
return switch (r.term) {
.exited => |c| .{ .started = true, .code = c, .out = r.stdout, .err = r.stderr },
else => .{ .started = true, .unsure = true, .out = r.stdout, .err = r.stderr },
};
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
