// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Own process id and is-a-process-running check
// Flo: Windows: GetCurrentProcessId / OpenProcess + GetExitCodeProcess · POSIX: getpid / kill(pid, 0)
// I/O: a numeric process id > u32 pid / bool alive
// ===================================================================
pub const std = @import("std");
pub const builtin = @import("builtin");
pub const W = std.os.windows;
pub const CF = .{ .query_limited = @as(u32, 0x1000), .still_active = @as(u32, 259) };
extern "kernel32" fn GetCurrentProcessId() callconv(.winapi) u32;
extern "kernel32" fn OpenProcess(access: u32, inherit: c_int, pid: u32) callconv(.winapi) ?W.HANDLE;
extern "kernel32" fn GetExitCodeProcess(h: W.HANDLE, code: *u32) callconv(.winapi) c_int;
extern "kernel32" fn CloseHandle(h: W.HANDLE) callconv(.winapi) c_int;
pub fn selfPid() u32 {
if (comptime builtin.os.tag == .windows) return GetCurrentProcessId();
if (comptime builtin.os.tag == .wasi) return 0;
return @intCast(std.c.getpid());
}
pub fn alive(pid: u32) bool {
if (pid == 0) return true;
if (comptime builtin.os.tag == .windows) {
const h = OpenProcess(CF.query_limited, 0, pid) orelse return false;
defer _ = CloseHandle(h);
var code: u32 = 0;
if (GetExitCodeProcess(h, &code) == 0) return true;
return code == CF.still_active;
}
if (comptime builtin.os.tag == .wasi) return true;
if (pid > std.math.maxInt(i32)) return false;
std.posix.kill(@intCast(pid), @enumFromInt(0)) catch |e| return e != error.ProcessNotFound;
return true;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
