// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors with what, why and fix text, and the exit code of each
// Flo: error value > exit code (2 usage, 4 blocked, 1 fail) > 3-part message
// I/O: error value (caller) > Mesg struct and exit code
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadFile, BadRowz, BadChan, BadSkuz, BadText, BadNumb, BadSpan, BadPric, BadDisc, BadKind, BadStat, BadSeen, BadRefz, BadRemo, BadDcod, BadPhas, NotFound, Clash, NotYet, Locked, FileClash, OutbClash, ClockBad, SqliOpen, SqliExec, SqliPrep, SqliBind, SqliStep };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: hs-flas-sche help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadFile, error.BadRowz, error.BadChan, error.BadSkuz, error.BadText, error.BadNumb, error.BadSpan, error.BadPric, error.BadDisc, error.BadKind, error.BadStat, error.BadSeen, error.BadRefz, error.BadRemo, error.BadDcod, error.BadPhas => CF.usag, error.Clash, error.NotYet, error.Locked, error.FileClash, error.OutbClash => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: hs-flas-sche help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.BadFile => .{ .what = "bad input file", .whyz = "missing, unreadable, too big, wrong format or an unknown column", .fixz = "check the path, --format csv|jsonl, impo_file_maxz and the column names in HOW-TO.md" },
error.BadRowz => .{ .what = "bad row", .whyz = "not valid CSV or JSONL: bad quote, too many columns, unknown key or not an object", .fixz = "fix that row (one row per line)" },
error.BadText => .{ .what = "bad text", .whyz = "too long, control characters or not UTF-8", .fixz = "keep each text field under text_byte_maxz bytes of plain text" },
error.BadSeen => .{ .what = "bad date", .whyz = "not YYYY-MM-DD, an ISO UTC time or epoch milliseconds, or in the future", .fixz = "pass like 2026-12-03 or 2026-12-03T08:00:00Z" },
error.BadChan => .{ .what = "bad channel", .whyz = "the channel is not in chan_list", .fixz = "use a name from chan_list, e.g. tkvn" },
error.BadSkuz => .{ .what = "bad sku", .whyz = "empty, over skuz_maxz chars, or a char other than a-z 0-9 . _ -", .fixz = "use the product code without spaces, e.g. cars_k3m9_qxh7" },
error.BadSpan => .{ .what = "bad time span", .whyz = "a time is missing or not YYYY-MM-DDThh:mm:ssZ or epoch, the start is in the past or too far ahead (hori_days), or the length is outside dura_minz to dura_maxz minutes", .fixz = "pass a start from now on and an end 5 minutes to a few hours later" },
error.BadPric => .{ .what = "bad price", .whyz = "not a whole number from 1 to pric_maxz (whole VND)", .fixz = "pass digits only, e.g. 150000" },
error.BadDisc => .{ .what = "bad deal price", .whyz = "the deal price is not lower than the normal price, or the cut is over disc_maxz percent", .fixz = "set the deal price below the normal price, within disc_maxz" },
error.BadNumb => .{ .what = "bad number", .whyz = "not a whole number, negative or over its limit", .fixz = "pass digits only, within the limits in CONFIG.md" },
error.BadKind => .{ .what = "bad receipt kind", .whyz = "not one of okay fail", .fixz = "okay = the channel did it, fail = it refused" },
error.BadPhas => .{ .what = "bad phase", .whyz = "not one of start stop", .fixz = "start = the deal price went on, stop = it went off" },
error.BadStat => .{ .what = "bad status", .whyz = "not one of plan live done miss canc wait", .fixz = "use one of those words" },
error.BadRefz => .{ .what = "bad receipt ref", .whyz = "empty, not 1 to 80 chars of a-z 0-9 : . _ -, or the same ref was already saved with another shop id", .fixz = "use a new ref per receipt, e.g. the adapter call id" },
error.BadRemo => .{ .what = "bad channel id", .whyz = "not 1 to 64 chars of a-z 0-9 : . _ -", .fixz = "copy the channel's own id as is" },
error.BadDcod => .{ .what = "bad deal code", .whyz = "empty, over 24 chars, or a char other than a-z 0-9 . _ -", .fixz = "copy the deal code from list, e.g. fd12" },
error.NotFound => .{ .what = "not found", .whyz = "no deal has that id or code", .fixz = "find it with: hs-flas-sche list" },
error.Clash => .{ .what = "deal clash", .whyz = "this sku already has a deal on this channel that overlaps, or the same start already began", .fixz = "cancel the other deal (retr), or pick a time with no overlap" },
error.NotYet => .{ .what = "phase not reached", .whyz = "a receipt came for a start or stop that has not happened yet", .fixz = "run tick first, and send the receipt after its event" },
error.Locked => .{ .what = "another run is active", .whyz = "flas.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.FileClash => .{ .what = "db file clash", .whyz = "flas.db is not ours (wrong application id)", .fixz = "move it aside by hand, then rerun" },
error.OutbClash => .{ .what = "outbox file exists", .whyz = "outb never overwrites a file", .fixz = "wait one second and rerun, or move the old file aside" },
error.ClockBad => .{ .what = "clock out of range", .whyz = "system time is before 2026-01-01", .fixz = "set the system clock" },
error.SqliOpen => .{ .what = "db open failed", .whyz = "SQLite could not open flas.db", .fixz = "check the data folder and its rights" },
error.SqliExec => .{ .what = "db statement failed", .whyz = "SQLite refused a statement", .fixz = "rerun; if it repeats, copy flas.db aside and report it" },
error.SqliPrep => .{ .what = "db prepare failed", .whyz = "SQLite could not prepare a statement", .fixz = "rerun; if it repeats, report it" },
error.SqliBind => .{ .what = "db bind failed", .whyz = "a value did not fit the statement", .fixz = "rerun; if it repeats, report it" },
error.SqliStep => .{ .what = "db step failed", .whyz = "SQLite stopped while reading or writing", .fixz = "rerun; check the disk space" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "rerun; if it repeats, report it" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
