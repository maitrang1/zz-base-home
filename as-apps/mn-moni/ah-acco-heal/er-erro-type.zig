// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadSnap, StatBad, Locked };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: ah-acco-heal help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadSnap => CF.usag, error.StatBad, error.Locked => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) { error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: ah-acco-heal help" }, error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" }, error.BadSnap => .{ .what = "bad snapshot file", .whyz = "the --file input is missing, too big, not JSON lines, or a line has a bad or unknown field (line named above)", .fixz = "fix the file (format: do-documents/CONFIG.md); nothing was loaded" }, error.StatBad => .{ .what = "state unreadable", .whyz = "acco-snap.json or heal-outb.ndjson is damaged, over its cap, or cannot be read or written", .fixz = "check both files in the data folder (stat shows it); over the cap, move the outbox aside by hand" }, error.Locked => .{ .what = "another run is active", .whyz = "heal.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" }, else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
