// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Run the AI program as a child process: the Claude Code CLI, started inside the work folder so its Read tool sees only the photo copies; forked from pp-prod-part ru-desc-call
// Flo: smar.clau_exec + clau_argz > prompt on stdin > run in the work folder (capped output, timeout) > answer text
// I/O: Smar + work folder + prompt (caller) > answer text; AiFail when nothing answers
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const logz = @import("lo-logz-line.zig");
const CF = .{ .outz = 262144 };
pub const AskFn = *const fn (allo: std.mem.Allocator, iozz: std.Io, smar: cfgz.Smar, cwd: []const u8, prom: []const u8) anyerror![]const u8;
fn argvOf(allo: std.mem.Allocator, exe: []const u8, args: []const []const u8) ![]const []const u8 { var out: std.ArrayList([]const u8) = .empty; try out.append(allo, exe); for (args) |arg| try out.append(allo, arg); return out.items; }
fn runOne(allo: std.mem.Allocator, iozz: std.Io, smar: cfgz.Smar, cwd: []const u8, argv: []const []const u8, stdn: []const u8) ![]const u8 { var child = try std.process.spawn(iozz, .{ .argv = argv, .cwd = .{ .path = cwd }, .create_no_window = true, .stdin = .pipe, .stdout = .pipe, .stderr = .pipe }); defer child.kill(iozz); child.stdin.?.writeStreamingAll(iozz, stdn) catch {}; child.stdin.?.close(iozz); child.stdin = null;
var bufz: std.Io.File.MultiReader.Buffer(2) = undefined; var mrdr: std.Io.File.MultiReader = undefined; mrdr.init(allo, iozz, bufz.toStreams(), &.{ child.stdout.?, child.stderr.? }); defer mrdr.deinit(); const tout: std.Io.Timeout = .{ .duration = .{ .raw = .fromMilliseconds(@as(i64, smar.time_secs) * 1000), .clock = .awake } };
while (mrdr.fill(64, tout)) |_| { if (mrdr.reader(0).buffered().len > CF.outz or mrdr.reader(1).buffered().len > CF.outz) return error.StreamTooLong; } else |err3| switch (err3) { error.EndOfStream => {}, else => |erx| return erx } try mrdr.checkAnyError(); const term = try child.wait(iozz); if (term != .exited or term.exited != 0) return error.AiExit; return std.mem.trim(u8, try mrdr.toOwnedSlice(0), " \r\n\t"); }
pub fn ask(allo: std.mem.Allocator, iozz: std.Io, smar: cfgz.Smar, cwd: []const u8, prom: []const u8) ![]const u8 { const argv = try argvOf(allo, smar.clau_exec, smar.clau_argz); const text = runOne(allo, iozz, smar, cwd, argv, prom) catch |err3| { logz.logz("look", .warn, "AI program did not answer", @errorName(err3), "check smar.clau_exec and that the program is logged in"); return error.AiFail; }; if (text.len == 0) return error.AiFail; return text; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
