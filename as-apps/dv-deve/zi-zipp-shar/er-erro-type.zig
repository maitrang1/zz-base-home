// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .find = 3, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoFold, NoZipp, BadZipp, TooBigg, Finding, Locked };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: zi-zipp-shar help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig => CF.usag, error.Finding => CF.find, error.Locked => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) { error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: zi-zipp-shar help" }, error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" }, error.NoFold => .{ .what = "folder not found", .whyz = "the folder argument is missing or not a folder", .fixz = "pass the path of an existing folder" }, error.NoZipp => .{ .what = "zip not found", .whyz = "the zip argument is missing or not a file", .fixz = "pass the path of an existing .zip" }, error.BadZipp => .{ .what = "not a valid zip", .whyz = "the end record or a header is broken", .fixz = "make the zip again with: zi-zipp-shar pack" }, error.TooBigg => .{ .what = "too big", .whyz = "a file or the whole zip passes the limit in aa-conf-main.json", .fixz = "leave big files out of the folder or raise the limit" }, error.Finding => .{ .what = "findings", .whyz = "the folder holds a secret-like value", .fixz = "swap it for a fake sample in the staged copy, then pack again" }, error.Locked => .{ .what = "another run is active", .whyz = "run.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" }, else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check status" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
