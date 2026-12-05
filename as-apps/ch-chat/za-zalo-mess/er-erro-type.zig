// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to what/why/fix text
// I/O: anyerror (caller) > u8 exit code + Mesg (logged as 2 lines)
// ===================================================================
const std = @import("std");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .find = 3, .bloc = 4 };
pub const Erro = error{ NoConsent, Busy, BadUsage, BadConfig, NoPart, Halted, NeedLogin, NoBrowser, BrowFail, Timeout, Closed, BadHandshake, BadFrame, CdpError, TooBig, LaunchTimeout, NoPage, NoBridge, BadRecord, SqliOpen, SqliExec, SqliPrep, SqliBind, SqliStep, HandTask, Fail };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoPart => CF.usag, error.NoBridge, error.BadRecord => CF.find, error.Halted, error.NeedLogin, error.NoConsent, error.Busy, error.HandTask => CF.bloc, else => CF.fail }; }
pub fn mesgAny(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or account", .fixz = "run: za-zalo-mess help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has an unknown key or a bad value", .fixz = "fix the key or remove the file for defaults" },
error.NoPart => .{ .what = "partner not set", .whyz = "part_iden and part_fold pick the data folder", .fixz = "set both in aa-conf-main.json (id and fold from: pn-part-dire view <email>)" },
error.NoConsent => .{ .what = "risk not accepted", .whyz = "Zalo does not allow automation; you must accept the risk once", .fixz = "run: za-zalo-mess setup --yes" },
error.NeedLogin => .{ .what = "login needed", .whyz = "Zalo Web shows the QR page", .fixz = "run: za-zalo-mess login and scan the QR with the Zalo phone app" },
error.Halted => .{ .what = "halted", .whyz = "lock, captcha, warning or login-elsewhere seen on the page", .fixz = "open Zalo by hand, clear it, then run again" },
error.NoBrowser => .{ .what = "no browser", .whyz = "Chrome or Edge not found", .fixz = "install Chrome or set brow_exec_path" },
error.BrowFail => .{ .what = "browser failed", .whyz = "launch or page command failed", .fixz = "close other runs, retry" },
error.LaunchTimeout => .{ .what = "browser start timeout", .whyz = "no debug port file appeared", .fixz = "close Chrome windows that use the reader profile, retry" },
error.Timeout => .{ .what = "timeout", .whyz = "no answer in time", .fixz = "retry later" },
error.NoBridge => .{ .what = "data layer not found", .whyz = "Zalo Web changed: a needed internal module is missing", .fixz = "run: za-zalo-mess probe and report the missing names" },
error.BadRecord => .{ .what = "bad record", .whyz = "the page returned a message in an unknown shape", .fixz = "run: za-zalo-mess probe" },
error.Busy => .{ .what = "already running", .whyz = "another run holds the lock", .fixz = "wait for it, or run: za-zalo-mess stop" },
error.HandTask => .{ .what = "your turn", .whyz = "this step (QR scan) is for you only", .fixz = "finish it in the browser window, then run again" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check status" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
