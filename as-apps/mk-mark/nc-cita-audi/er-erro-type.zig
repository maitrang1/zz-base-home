// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .find = 3, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadCite, BadHist, Locked, HttpFail, Timeout, TooBig };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: nc-cita-audi help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig => CF.usag, error.BadCite => CF.find, error.Locked => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) { error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: nc-cita-audi help" }, error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" }, error.BadCite => .{ .what = "cites file has problems", .whyz = "missing, not valid JSON, or a row breaks a rule", .fixz = "run: nc-cita-audi cites, fix each row it lists" }, error.BadHist => .{ .what = "audit history is unreadable", .whyz = "a line is not valid JSON", .fixz = "move the history file aside by hand; do not edit it" }, error.Locked => .{ .what = "another run is active", .whyz = "ncit.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" }, error.HttpFail => .{ .what = "web call failed", .whyz = "no network, bad TLS or the site closed the connection", .fixz = "check the network, then rerun" }, error.Timeout => .{ .what = "no answer in time", .whyz = "the site did not answer within time_secs", .fixz = "rerun later or raise time_secs" }, error.TooBig => .{ .what = "page too big", .whyz = "the answer is over 4 MB", .fixz = "save the page by hand and use fetc_pick_main file" }, else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check status" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
