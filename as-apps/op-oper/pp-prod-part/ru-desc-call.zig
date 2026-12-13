// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Run the AI tool as a child process: Claude Code CLI, then llama.cpp; forked from pt-prod-temp ru-spec-call
// Flo: for each tool in smar.chai_orde > prompt at {p} in argv, else on stdin (Windows .cmd shims refuse newline args) > run in the data folder (capped output, timeout) > first answer wins
// I/O: Smar + prompt (caller) > answer text; sends the prompt to that tool only; AiFail when nothing answers
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const logz = @import("lo-logz-line.zig");
const CF = .{ .outz = 262144 };
pub const AskFn = *const fn (allo: std.mem.Allocator, iozz: std.Io, smar: cfgz.Smar, cwd: []const u8, prom: []const u8) anyerror![]const u8;
fn hasSlot(args: []const []const u8) bool { for (args) |arg| { if (std.mem.eql(u8, arg, "{p}")) return true; } return false; }
fn argvOf(allo: std.mem.Allocator, exe: []const u8, args: []const []const u8, prom: []const u8) ![]const []const u8 { var out: std.ArrayList([]const u8) = .empty; try out.append(allo, exe); for (args) |arg| try out.append(allo, if (std.mem.eql(u8, arg, "{p}")) prom else arg); return out.items; }
fn runOne(allo: std.mem.Allocator, iozz: std.Io, smar: cfgz.Smar, cwd: []const u8, argv: []const []const u8, stdn: ?[]const u8) ![]const u8 { var child = try std.process.spawn(iozz, .{ .argv = argv, .cwd = .{ .path = cwd }, .create_no_window = true, .stdin = if (stdn != null) .pipe else .ignore, .stdout = .pipe, .stderr = .pipe }); defer child.kill(iozz); if (stdn) |text| { child.stdin.?.writeStreamingAll(iozz, text) catch {}; child.stdin.?.close(iozz); child.stdin = null; }
var bufz: std.Io.File.MultiReader.Buffer(2) = undefined; var mrdr: std.Io.File.MultiReader = undefined; mrdr.init(allo, iozz, bufz.toStreams(), &.{ child.stdout.?, child.stderr.? }); defer mrdr.deinit(); const tout: std.Io.Timeout = .{ .duration = .{ .raw = .fromMilliseconds(@as(i64, smar.time_secs) * 1000), .clock = .awake } };
while (mrdr.fill(64, tout)) |_| { if (mrdr.reader(0).buffered().len > CF.outz or mrdr.reader(1).buffered().len > CF.outz) return error.StreamTooLong; } else |err3| switch (err3) { error.EndOfStream => {}, else => |erx| return erx } try mrdr.checkAnyError(); const term = try child.wait(iozz); if (term != .exited or term.exited != 0) return error.AiExit; return std.mem.trim(u8, try mrdr.toOwnedSlice(0), " \r\n\t"); }
pub fn ask(allo: std.mem.Allocator, iozz: std.Io, smar: cfgz.Smar, cwd: []const u8, prom: []const u8) ![]const u8 { for (smar.chai_orde) |tool| { const claz = std.mem.eql(u8, tool, "clau"); const exe = if (claz) smar.clau_exec else smar.llam_exec; const args = if (claz) smar.clau_argz else smar.llam_argz; if (exe.len == 0) continue; const argv = try argvOf(allo, exe, args, prom); const text = runOne(allo, iozz, smar, cwd, argv, if (hasSlot(args)) null else prom) catch |err3| { logz.logz("desc", .warn, "AI tool did not answer", @errorName(err3), "check the tool path in smar"); continue; }; if (text.len > 0) return text; } return error.AiFail; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
