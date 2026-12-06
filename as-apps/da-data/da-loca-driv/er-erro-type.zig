// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to what/why/fix text
// I/O: anyerror (caller) > u8 exit code + Mesg (logged as 2 lines)
// ===================================================================
const std = @import("std");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .find = 3, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoClient, NoToken, Unauth, Denied, QuotaFull, NotFound, Conflict, Throttle, Server, HttpFail, Timeout, BadReply, TooBig, AuthWait, AuthState, NoSource, Locked, Corrupt, SessGone, BadTable, FileChanged, NoIndex, TooDeep, Inherited, Fail };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig => CF.usag, error.NoSource, error.NoIndex, error.NotFound => CF.find, error.NoClient, error.NoToken, error.Denied, error.QuotaFull, error.AuthWait, error.Locked => CF.bloc, else => CF.fail }; }
pub fn mesgAny(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or argument", .fixz = "run: da-loca-driv help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has an unknown key or a bad value", .fixz = "fix the key named above (CONFIG.md lists them all)" },
error.NoClient => .{ .what = "no client id", .whyz = "gdri_clie_idzz is empty and id-clie-gdri-iden.txt is missing", .fixz = "make the Google app once and save its client id (HOW-TO step 2)" },
error.NoToken => .{ .what = "not signed in", .whyz = "no saved Google login", .fixz = "run: da-loca-driv auth" },
error.Unauth => .{ .what = "login rejected", .whyz = "Google refused the token", .fixz = "run: da-loca-driv auth" },
error.Denied => .{ .what = "access denied", .whyz = "Google refused this call", .fixz = "check the app's Drive and Sheets APIs are on, then run auth again" },
error.QuotaFull => .{ .what = "Drive is full", .whyz = "Google says no space is left", .fixz = "free space in Drive, then run again" },
error.NotFound => .{ .what = "not found", .whyz = "no such source, file or Drive item", .fixz = "check the name with: da-loca-driv status" },
error.Throttle => .{ .what = "Google says slow down", .whyz = "rate limit (429)", .fixz = "wait, the next run continues" },
error.Server => .{ .what = "Google error", .whyz = "5xx answer", .fixz = "wait, the next run continues" },
error.Timeout => .{ .what = "timeout", .whyz = "no answer in time", .fixz = "check the network, or raise time_secs" },
error.BadReply => .{ .what = "bad reply", .whyz = "the answer has an unknown shape", .fixz = "retry; if it stays, update the tool" },
error.AuthWait => .{ .what = "sign-in not finished", .whyz = "no answer from the browser in time", .fixz = "run auth again and finish the page within the time" },
error.AuthState => .{ .what = "sign-in refused", .whyz = "the browser reply did not match this request", .fixz = "run auth again, use only the page it opens" },
error.NoSource => .{ .what = "no source folder", .whyz = "a folder in srcs_list does not exist", .fixz = "fix srcs_list or plug the drive in" },
error.Locked => .{ .what = "already running", .whyz = "another live run holds the lock", .fixz = "wait for it to finish" },
error.Corrupt => .{ .what = "upload check failed", .whyz = "Drive's md5 differs from the local file", .fixz = "run sync again" },
error.FileChanged => .{ .what = "file changed while sending", .whyz = "it got shorter during the upload", .fixz = "run sync again when the file is quiet" },
error.TooDeep => .{ .what = "share refused", .whyz = "Google allows 5 folder levels under one shared folder, or the folder holds an item this app did not create", .fixz = "share a folder with fewer levels (shar_root), or share it while it is still shallow" },
error.Inherited => .{ .what = "grant is inherited", .whyz = "the access comes from a shared parent folder, this folder has no grant of its own", .fixz = "nothing to do, or remove the grant on the parent folder" },
error.NoIndex => .{ .what = "nothing synced yet", .whyz = "the index file does not exist", .fixz = "run: da-loca-driv sync --live" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check status" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
