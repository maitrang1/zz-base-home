// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Run one gate tool (lw-clai-chec, ai-labe-stam, ap-queu-gate) as a child process: text on stdin, capped stdout, timeout, exit code; forked from sc-scri-writ ru-copy-call
// Flo: spawn exe + args (cwd = our data folder) > write stdin, close > read stdout + stderr (cap, timeout) > wait > Outp (exit code, stdout)
// I/O: exe + args + stdin text (caller) > Outp; ToolFail when it cannot run or is stopped
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .outz = 1048576 };
pub const Outp = struct { code: u8, text: []const u8 };
pub const ToolFn = *const fn (allo: std.mem.Allocator, iozz: std.Io, argv: []const []const u8, stdn: []const u8, secs: u32, cwd: []const u8) anyerror!Outp;
pub fn run(allo: std.mem.Allocator, iozz: std.Io, argv: []const []const u8, stdn: []const u8, secs: u32, cwd: []const u8) !Outp { var child = std.process.spawn(iozz, .{ .argv = argv, .cwd = .{ .path = cwd }, .create_no_window = true, .stdin = .pipe, .stdout = .pipe, .stderr = .pipe }) catch |err3| { logz.logz("tool", .warn, "gate tool did not start", argv[0], @errorName(err3)); return error.ToolFail; }; defer child.kill(iozz); child.stdin.?.writeStreamingAll(iozz, stdn) catch {}; child.stdin.?.close(iozz); child.stdin = null;
var bufz: std.Io.File.MultiReader.Buffer(2) = undefined; var mrdr: std.Io.File.MultiReader = undefined; mrdr.init(allo, iozz, bufz.toStreams(), &.{ child.stdout.?, child.stderr.? }); defer mrdr.deinit(); const tout: std.Io.Timeout = .{ .duration = .{ .raw = .fromMilliseconds(@as(i64, secs) * 1000), .clock = .awake } };
while (mrdr.fill(64, tout)) |_| { if (mrdr.reader(0).buffered().len > CF.outz or mrdr.reader(1).buffered().len > CF.outz) return error.ToolFail; } else |err3| switch (err3) { error.EndOfStream => {}, else => { logz.logz("tool", .warn, "gate tool timed out or broke its pipe", argv[0], "raise tool_secs or check the tool"); return error.ToolFail; } } mrdr.checkAnyError() catch return error.ToolFail; const term = child.wait(iozz) catch return error.ToolFail; const code: u8 = switch (term) { .exited => |cc| cc, else => return error.ToolFail }; return .{ .code = code, .text = try mrdr.toOwnedSlice(0) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
