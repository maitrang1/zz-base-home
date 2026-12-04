// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors: one place for exit code and the 3-part message
// Flo: Erro set > exitCode maps to 0-4 > mesg gives what, why, fix > usag logs a usage error
// I/O: error value > exit code, message parts
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadBody, NoKind, TooBig, NoAsk, Pending, Denied, Expired, Changed, Used, Done, NotAppr, SelfAppr, WrongFrom, KeyClash, LedgerBad, Locked };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: ap-queu-gate help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadBody => CF.usag, error.NoKind, error.TooBig, error.NoAsk, error.Pending, error.Denied, error.Expired, error.Changed, error.Used, error.Done, error.NotAppr, error.SelfAppr, error.WrongFrom, error.KeyClash, error.LedgerBad, error.Locked => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag, bad value or missing value", .fixz = "run: ap-queu-gate help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.BadBody => .{ .what = "action unreadable or empty", .whyz = "the --file path cannot be read or holds nothing", .fixz = "pass --file <path> or --file - (stdin) with the raw action" },
error.NoKind => .{ .what = "kind not listed", .whyz = "no kind_list row has that name", .fixz = "run: ap-queu-gate kind, then use a listed name or add a row" },
error.TooBig => .{ .what = "action too big", .whyz = "the action is over body_byte_maxz", .fixz = "shorten it, or raise body_byte_maxz" },
error.NoAsk => .{ .what = "no such ask", .whyz = "the ledger has no ask with that id", .fixz = "run: ap-queu-gate list --st all" },
error.Pending => .{ .what = "not approved yet", .whyz = "nobody said yes or no so far", .fixz = "wait for the answer, or ask the approver; do not act" },
error.Denied => .{ .what = "denied", .whyz = "the approver said no", .fixz = "do not act; make a new ask if the action changes" },
error.Expired => .{ .what = "expired = denied", .whyz = "no answer before the deadline, or the yes was not used in time", .fixz = "do not act; make a new ask" },
error.Changed => .{ .what = "action changed", .whyz = "the action bytes or the --hash do not match what was asked", .fixz = "do not act; make a new ask with the new action" },
error.Used => .{ .what = "already used", .whyz = "this approval was taken once; it is single use", .fixz = "make a new ask for a new run" },
error.Done => .{ .what = "already decided", .whyz = "this ask has a yes or no already", .fixz = "run: ap-queu-gate show --id <id>" },
error.NotAppr => .{ .what = "not an approver", .whyz = "the --by name is not in appr_list", .fixz = "use a listed approver name, or add it to appr_list" },
error.SelfAppr => .{ .what = "self approval", .whyz = "the --by name is the job that asked", .fixz = "a person must decide" },
error.WrongFrom => .{ .what = "wrong job", .whyz = "the --from job is not the one that asked", .fixz = "only the asking job may take its approval" },
error.KeyClash => .{ .what = "key reused for another action", .whyz = "an ask with this --from and --key has different action bytes", .fixz = "use a new --key for a new action" },
error.LedgerBad => .{ .what = "approval ledger unreadable", .whyz = "a row is damaged, the file is over ledg_byte_maxz, or it cannot be read or written", .fixz = "nothing changes; check queu-ledg.ndjson in the data folder by hand" },
error.Locked => .{ .what = "another run is active", .whyz = "queu.lock in the data folder is held by a live process", .fixz = "retry in a moment" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
