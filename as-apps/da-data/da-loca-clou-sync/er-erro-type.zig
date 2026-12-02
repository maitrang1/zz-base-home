// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to what/why/fix text
// I/O: anyerror (caller) > u8 exit code + Mesg (logged as 2 lines)
// ===================================================================
const std = @import("std");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .find = 3, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoKey, KeyExists, BadKey, BadSegment, Corrupt, TooBig, NoClient, NoToken, Unauth, Denied, QuotaFull, NotFound, Conflict, Throttle, Server, HttpFail, Timeout, BadReply, AuthWait, AuthState, NoSource, HandTask, Fail };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig => CF.usag, error.TooBig, error.Corrupt, error.BadSegment, error.NoSource => CF.find, error.NoKey, error.KeyExists, error.NoClient, error.NoToken, error.Denied, error.QuotaFull, error.AuthWait, error.HandTask => CF.bloc, else => CF.fail }; }
pub fn mesgAny(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command or flag", .fixz = "run: da-loca-clou-sync help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has an unknown key or a bad value", .fixz = "fix the key or remove the file for defaults" },
error.NoKey => .{ .what = "no encryption key", .whyz = "files are encrypted before upload and no key exists", .fixz = "run: da-loca-clou-sync key init (or key restore <code>)" },
error.KeyExists => .{ .what = "key already exists", .whyz = "a key is never overwritten", .fixz = "keep it, or move the old key file aside by hand first" },
error.BadKey => .{ .what = "bad recovery code", .whyz = "wrong length, wrong letters or the check failed", .fixz = "retype the code, groups may be split by dashes" },
error.BadSegment => .{ .what = "not a segment", .whyz = "file is too short or has the wrong header", .fixz = "use a .seg file made by this tool" },
error.Corrupt => .{ .what = "cannot decrypt", .whyz = "wrong key or damaged file", .fixz = "run: da-loca-clou-sync key restore <code> on a clean device" },
error.TooBig => .{ .what = "file too big", .whyz = "segment is over segm_maxx_byte", .fixz = "seal smaller segments in the source app" },
error.NoClient => .{ .what = "no client id", .whyz = "the vendor app id is empty in the config", .fixz = "create the vendor app once and set its client id (see HOW-TO)" },
error.NoToken => .{ .what = "not signed in", .whyz = "no saved login for this vendor", .fixz = "run: da-loca-clou-sync auth" },
error.Unauth => .{ .what = "login rejected", .whyz = "the vendor refused the token", .fixz = "run: da-loca-clou-sync auth" },
error.Denied => .{ .what = "access denied", .whyz = "the vendor refused this call", .fixz = "check the app scopes and the account, then run auth again" },
error.QuotaFull => .{ .what = "storage full", .whyz = "the vendor says no space is left", .fixz = "free space or pick another vendor in vend_pick_main" },
error.AuthWait => .{ .what = "sign-in not finished", .whyz = "no answer from the browser in time", .fixz = "run auth again and finish the page within the time" },
error.AuthState => .{ .what = "sign-in refused", .whyz = "the browser reply did not match this request", .fixz = "run auth again, use only the page it opens" },
error.Throttle => .{ .what = "vendor says slow down", .whyz = "rate limit (429)", .fixz = "wait, the next run continues" },
error.Server => .{ .what = "vendor error", .whyz = "5xx answer", .fixz = "wait, the next run continues" },
error.Timeout => .{ .what = "timeout", .whyz = "no answer in time", .fixz = "check the network, retry later" },
error.BadReply => .{ .what = "bad reply", .whyz = "the vendor answer has an unknown shape", .fixz = "retry; if it stays, update the tool" },
error.NoSource => .{ .what = "no source folder", .whyz = "a configured outbox folder does not exist", .fixz = "run the source app first, or fix srcs_list" },
error.HandTask => .{ .what = "your turn", .whyz = "this step needs you (sign-in click or client id)", .fixz = "follow HOW-TO, then run again" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check status" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
