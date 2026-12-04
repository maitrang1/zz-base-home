// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors: one place for exit code and the 3-part message
// Flo: Erro set > exitCode maps to 0/2/3/4 > mesg gives what, why, fix > usag logs a usage error
// I/O: error value > exit code, message parts
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .refu = 3, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, OutsideHours, CapHit, LedgerBad, Locked };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: tm-hour-gate help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig => CF.usag, error.OutsideHours, error.CapHit => CF.refu, error.LedgerBad, error.Locked => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag, bad value, missing value, or an unknown channel name", .fixz = "run: tm-hour-gate help (or: tm-hour-gate chan)" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.OutsideHours => .{ .what = "outside send hours", .whyz = "the channel's send-hours window is closed right now", .fixz = "do not send; wait for the window to open" },
error.CapHit => .{ .what = "frequency cap hit", .whyz = "this contact already has cap_count sends on this channel inside cap_dayz", .fixz = "do not send; wait for an older send to fall out of the window" },
error.LedgerBad => .{ .what = "hour ledger unreadable", .whyz = "a row is damaged, the file is over ledg_byte_maxz, or it cannot be read or written", .fixz = "nothing changes; check hour-ledg.ndjson in the data folder by hand" },
error.Locked => .{ .what = "another run is active", .whyz = "hour.lock in the data folder is held by a live process", .fixz = "retry in a moment" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
