// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadId, BadSrc, BadWord, NoChan, NoPurp, LedgerBad, Locked };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: cn-cons-ledg help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadId, error.BadSrc, error.BadWord => CF.usag, error.NoChan, error.NoPurp, error.LedgerBad, error.Locked => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) { error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: cn-cons-ledg help" }, error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" }, error.BadId => .{ .what = "bad contact id", .whyz = "1 to 80 chars of a-z A-Z 0-9 _ . : @ + - only", .fixz = "pass the channel's opaque id, e.g. the Zalo user id" }, error.BadSrc => .{ .what = "bad source", .whyz = "--src must be a short name (a-z 0-9 _, up to 40)", .fixz = "say where consent came from, e.g. web_form, oa_chat, stop_keyword" }, error.BadWord => .{ .what = "bad wording", .whyz = "a grant needs the exact consent text shown, UTF-8, within word_byte_maxz", .fixz = "pass --word with the text the person agreed to" }, error.NoChan => .{ .what = "channel not listed", .whyz = "chan_list in the config has no such channel", .fixz = "run: cn-cons-ledg chan, then use a listed name or add it" }, error.NoPurp => .{ .what = "purpose not listed", .whyz = "purp_list in the config has no such purpose", .fixz = "run: cn-cons-ledg chan, then use a listed purpose or add it" }, error.LedgerBad => .{ .what = "consent ledger unreadable", .whyz = "a row is damaged, the file is over ledg_byte_maxz, or it cannot be read or written", .fixz = "treat as no consent; check cons-ledg.ndjson in the data folder by hand" }, error.Locked => .{ .what = "another run is active", .whyz = "cons.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" }, else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
