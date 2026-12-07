// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors with what, why and fix text, and the exit code of each
// Flo: error value > exit code (2 usage, 4 blocked, 1 fail) > 3-part message
// I/O: error value (caller) > Mesg struct and exit code
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadFile, BadRowz, BadPlat, BadHand, BadText, BadNumb, BadCamp, BadCode, BadRewd, BadKind, BadStat, BadSeen, BadRefz, NotFound, Taken, Dupl, Retd, Locked, FileClash, OutbClash, ClockBad, SqliOpen, SqliExec, SqliPrep, SqliBind, SqliStep };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: gv-refe-code help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadFile, error.BadRowz, error.BadPlat, error.BadHand, error.BadText, error.BadNumb, error.BadCamp, error.BadCode, error.BadRewd, error.BadKind, error.BadStat, error.BadSeen, error.BadRefz => CF.usag, error.Taken, error.Dupl, error.Retd, error.Locked, error.FileClash, error.OutbClash => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: gv-refe-code help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.BadFile => .{ .what = "bad input file", .whyz = "missing, unreadable, too big, wrong format or an unknown column", .fixz = "check the path, --format csv|jsonl, impo_file_maxz and the column names in HOW-TO.md" },
error.BadRowz => .{ .what = "bad row", .whyz = "not valid CSV or JSONL: bad quote, too many columns, unknown key or not an object", .fixz = "fix that row (one row per line)" },
error.BadPlat => .{ .what = "bad channel", .whyz = "the channel is not in plat_list", .fixz = "use a name from plat_list, e.g. direct" },
error.BadHand => .{ .what = "bad customer id", .whyz = "empty, over 64 chars, or a char other than a-z 0-9 . _ -", .fixz = "pass the customer id or handle without spaces, e.g. cust.ngoc" },
error.BadText => .{ .what = "bad text", .whyz = "too long, control characters or not UTF-8", .fixz = "keep each text field under text_byte_maxz bytes of plain text" },
error.BadNumb => .{ .what = "bad number", .whyz = "not a whole number, negative, over its limit (qtyz_maxz, amnt_maxz) or a click row with an amount", .fixz = "pass digits only, within the limits in CONFIG.md" },
error.BadCamp => .{ .what = "bad campaign", .whyz = "empty, over 24 chars, or a char other than a-z 0-9 . _ -", .fixz = "use a short campaign word, e.g. tet26" },
error.BadCode => .{ .what = "bad code", .whyz = "not 4 to code_lenz_maxz chars of A-Z 0-9, or empty where a code is needed", .fixz = "copy the code from list, or leave it empty on impo to get one made" },
error.BadRewd => .{ .what = "bad reward amount", .whyz = "not a whole number from 0 to rewd_maxz (integer minor units)", .fixz = "pass digits only, e.g. 50000" },
error.BadKind => .{ .what = "bad usage kind", .whyz = "not one of clik sign ordr retn", .fixz = "clik = clicks, sign = referee signup, ordr = referee order with amount, retn = returned order" },
error.BadStat => .{ .what = "bad status", .whyz = "not one of act ret", .fixz = "use act or ret" },
error.BadSeen => .{ .what = "bad date", .whyz = "not YYYY-MM-DD, an ISO UTC time or epoch milliseconds, or in the future", .fixz = "pass like 2026-12-03 or 2026-12-03T08:00:00Z" },
error.BadRefz => .{ .what = "bad usage ref", .whyz = "empty, not 1 to 80 chars of a-z 0-9 : . _ -, or the same kind and ref were already saved with other numbers", .fixz = "use a new ref per row, e.g. the order id or a day stamp" },
error.NotFound => .{ .what = "not found", .whyz = "no code has that id or text", .fixz = "find it with: gv-refe-code list" },
error.Taken => .{ .what = "code already used", .whyz = "another customer or campaign has this code, even a retired one", .fixz = "leave the code empty to get one made, or pick another" },
error.Dupl => .{ .what = "already has an active code", .whyz = "this customer and campaign already have another active code", .fixz = "retire that code first (retr), or leave the code column empty" },
error.Retd => .{ .what = "code is retired", .whyz = "usage came in later than retr_grac_days after the code was retired", .fixz = "issue a new code, or raise retr_grac_days" },
error.Locked => .{ .what = "another run is active", .whyz = "refe.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.FileClash => .{ .what = "db file clash", .whyz = "refe.db is not ours (wrong application id)", .fixz = "move it aside by hand, then rerun" },
error.OutbClash => .{ .what = "outbox file exists", .whyz = "outb never overwrites a file", .fixz = "wait one second and rerun, or move the old file aside" },
error.ClockBad => .{ .what = "clock out of range", .whyz = "system time is before 2026-01-01", .fixz = "set the system clock" },
error.SqliOpen => .{ .what = "db open failed", .whyz = "SQLite could not open refe.db", .fixz = "check the data folder and its rights" },
error.SqliExec => .{ .what = "db statement failed", .whyz = "SQLite refused a statement", .fixz = "rerun; if it repeats, copy refe.db aside and report it" },
error.SqliPrep => .{ .what = "db prepare failed", .whyz = "SQLite could not prepare a statement", .fixz = "rerun; if it repeats, report it" },
error.SqliBind => .{ .what = "db bind failed", .whyz = "a value did not fit the statement", .fixz = "rerun; if it repeats, report it" },
error.SqliStep => .{ .what = "db step failed", .whyz = "SQLite stopped while reading or writing", .fixz = "rerun; check the disk space" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "rerun; if it repeats, report it" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
