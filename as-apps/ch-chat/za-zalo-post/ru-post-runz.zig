// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Start one tool (no shell) and return its exit code
// Flo: template words > whole-word slots filled > spawn > drain output until exit or timeout
// I/O: exe + template + slot values (caller) > exit code, -1 = did not run or ran too long
// ===================================================================
const std = @import("std");
const CF = .{ .outz = 4194304 };
pub const Slot = struct { name: []const u8 = "", text: []const u8 = "", acct: []const u8 = "", file: []const u8 = "" };
// a slot is a whole word: its value stays one argument, never split or joined
pub fn argvOf(allo: std.mem.Allocator, exec: []const u8, argz: []const []const u8, more: []const []const u8, slot: Slot) ![]const []const u8 { var out: std.ArrayList([]const u8) = .empty; try out.append(allo, exec); const eql = std.mem.eql; for (argz) |word| { try out.append(allo, if (eql(u8, word, "{name}")) slot.name else if (eql(u8, word, "{text}")) slot.text else if (eql(u8, word, "{acct}")) slot.acct else if (eql(u8, word, "{file}")) slot.file else word); } try out.appendSlice(allo, more); return out.items; }
fn runPipe(allo: std.mem.Allocator, iozz: std.Io, secs: u32, argv: []const []const u8, skipd: *bool, keep: ?*[]const u8) !std.process.Child.Term { var child = try std.process.spawn(iozz, .{ .argv = argv, .create_no_window = true, .stdin = .ignore, .stdout = .pipe, .stderr = .pipe }); defer child.kill(iozz);
var bufz: std.Io.File.MultiReader.Buffer(2) = undefined; var mrdr: std.Io.File.MultiReader = undefined; mrdr.init(allo, iozz, bufz.toStreams(), &.{ child.stdout.?, child.stderr.? }); defer mrdr.deinit(); const tout: std.Io.Timeout = .{ .duration = .{ .raw = .fromMilliseconds(@as(i64, secs) * 1000), .clock = .awake } };
while (mrdr.fill(64, tout)) |_| { if (mrdr.reader(0).buffered().len > CF.outz) mrdr.reader(0).tossBuffered(); if (mrdr.reader(1).buffered().len > CF.outz) mrdr.reader(1).tossBuffered(); } else |err3| switch (err3) { error.EndOfStream => {}, else => |erx| return erx } try mrdr.checkAnyError(); skipd.* = skipIn(mrdr.reader(0).buffered()); if (keep) |out| out.* = try allo.dupe(u8, mrdr.reader(0).buffered()); return child.wait(iozz); }
pub const Done = struct { code: i64, skipd: bool = false, out: []const u8 = "" };
// za-zalo-webs says "skip":1 for a message it already sent; the same exit 3 also means chat not found
pub fn skipIn(text: []const u8) bool { var from: usize = 0; while (std.mem.findPos(u8, text, from, "skip")) |pos| { from = pos + 4; var at = from; while (at < text.len and (text[at] == '"' or text[at] == ':' or text[at] == ' ')) at += 1; if (at < text.len and text[at] >= '1' and text[at] <= '9') return true; } return false; }
pub fn doneOf(allo: std.mem.Allocator, iozz: std.Io, secs: u32, argv: []const []const u8) Done { var skipd = false; var out: []const u8 = ""; const term = runPipe(allo, iozz, secs, argv, &skipd, &out) catch return .{ .code = -1 }; return switch (term) { .exited => |code| .{ .code = code, .skipd = skipd, .out = out }, else => .{ .code = -1, .out = out } }; }
pub fn exitOf(allo: std.mem.Allocator, iozz: std.Io, secs: u32, argv: []const []const u8) i64 { return doneOf(allo, iozz, secs, argv).code; }
// exit code and stdout, for a tool whose answer is read
pub const Text = struct { code: i64, out: []const u8 };
pub fn textOf(allo: std.mem.Allocator, iozz: std.Io, secs: u32, argv: []const []const u8) Text { var skipd = false; var out: []const u8 = ""; const term = runPipe(allo, iozz, secs, argv, &skipd, &out) catch return .{ .code = -1, .out = "" }; return switch (term) { .exited => |code| .{ .code = code, .out = out }, else => .{ .code = -1, .out = out } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
