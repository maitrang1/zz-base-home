// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadCamp, BadText, LedgBad, Locked };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: lw-disc-chec help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadCamp, error.BadText => CF.usag, error.LedgBad, error.Locked => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) { error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: lw-disc-chec help" }, error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" }, error.BadCamp => .{ .what = "campaign terms missing or bad", .whyz = "camp-term.json in the data folder is missing, invalid, or has no such campaign", .fixz = "run: lw-disc-chec camp, then fix camp-term.json (see do-documents/CONFIG.md)" }, error.BadText => .{ .what = "bad text input", .whyz = "no text, text is not UTF-8, has right-to-left marks, or is over text_byte_maxz", .fixz = "pass --text, --file or stdin with readable UTF-8 under the limit" }, error.LedgBad => .{ .what = "ledger unreadable", .whyz = "disc-ledg.ndjson is damaged, over ledg_byte_maxz, or cannot be read or written", .fixz = "check disc-ledg.ndjson in the data folder; over the cap, move it aside by hand" }, error.Locked => .{ .what = "another run is active", .whyz = "disc.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" }, else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
