// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors with what, why and fix text, and the exit code of each
// Flo: error value > exit code (2 usage, 4 blocked, 1 fail) > 3-part message
// I/O: error value (caller) > Mesg struct and exit code
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadFile, BadRowz, BadEvnt, BadCodz, BadOrdz, BadCust, BadNumb, BadSeen, BadMatc, NotFound, Retd, Unkn, Locked, FileClash, OutbClash, ClockBad, SqliOpen, SqliExec, SqliPrep, SqliBind, SqliStep };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: lk-refe-trac help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadFile, error.BadRowz, error.BadEvnt, error.BadCodz, error.BadOrdz, error.BadCust, error.BadNumb, error.BadSeen, error.BadMatc => CF.usag, error.Retd, error.Unkn, error.Locked, error.FileClash, error.OutbClash => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: lk-refe-trac help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.BadFile => .{ .what = "bad input file", .whyz = "missing, unreadable, too big, wrong format or an unknown column", .fixz = "check the path, --format csv|jsonl, impo_file_maxz and the column names in HOW-TO.md" },
error.BadRowz => .{ .what = "bad row", .whyz = "not valid CSV or JSONL: bad quote, too many columns, unknown key or not an object", .fixz = "fix that row (one row per line)" },
error.BadEvnt => .{ .what = "bad event line", .whyz = "not a JSON object with idkz, kind, codz, plat, hand, camp and timz", .fixz = "only feed outbox .ndj files of gv-refe-code" },
error.BadCodz => .{ .what = "bad code", .whyz = "empty or over 24 chars of A-Z 0-9", .fixz = "copy the code text from gv-refe-code, e.g. REFANN" },
error.BadOrdz => .{ .what = "bad order ref", .whyz = "empty, over 80 chars, or a char other than a-z 0-9 : . _ -", .fixz = "use the order id, e.g. ord-10234" },
error.BadCust => .{ .what = "bad customer id", .whyz = "empty, over 64 chars, or a char other than a-z 0-9 . _ -", .fixz = "pass the customer id without spaces, e.g. cust.ngoc" },
error.BadNumb => .{ .what = "bad number", .whyz = "not a whole number, negative or over amnt_maxz", .fixz = "pass digits only, within the limit in CONFIG.md" },
error.BadSeen => .{ .what = "bad date", .whyz = "not YYYY-MM-DD, an ISO UTC time or epoch milliseconds, or in the future", .fixz = "pass like 2026-12-03 or 2026-12-03T08:00:00Z" },
error.BadMatc => .{ .what = "bad match status", .whyz = "not one of pend conf unkn retd", .fixz = "use pend, conf, unkn or retd" },
error.NotFound => .{ .what = "not found", .whyz = "no order or code has that id or text", .fixz = "find it with: lk-refe-trac list" },
error.Retd => .{ .what = "code was retired past grace", .whyz = "the order came in later than retr_grac_days after the code was retired", .fixz = "this order is kept as unkn; raise retr_grac_days if this is wrong" },
error.Unkn => .{ .what = "code not known yet", .whyz = "no gv-refe-code event for this code has been read by inbx yet", .fixz = "run inbx against gv-refe-code's outbox first, then rerun trak" },
error.Locked => .{ .what = "another run is active", .whyz = "trac.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.FileClash => .{ .what = "db file clash", .whyz = "trac.db is not ours (wrong application id)", .fixz = "move it aside by hand, then rerun" },
error.OutbClash => .{ .what = "outbox file exists", .whyz = "outb never overwrites a file", .fixz = "wait one second and rerun, or move the old file aside" },
error.ClockBad => .{ .what = "clock out of range", .whyz = "system time is before 2026-01-01", .fixz = "set the system clock" },
error.SqliOpen => .{ .what = "db open failed", .whyz = "SQLite could not open trac.db", .fixz = "check the data folder and its rights" },
error.SqliExec => .{ .what = "db statement failed", .whyz = "SQLite refused a statement", .fixz = "rerun; if it repeats, copy trac.db aside and report it" },
error.SqliPrep => .{ .what = "db prepare failed", .whyz = "SQLite could not prepare a statement", .fixz = "rerun; if it repeats, report it" },
error.SqliBind => .{ .what = "db bind failed", .whyz = "a value did not fit the statement", .fixz = "rerun; if it repeats, report it" },
error.SqliStep => .{ .what = "db step failed", .whyz = "SQLite stopped while reading or writing", .fixz = "rerun; check the disk space" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "rerun; if it repeats, report it" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
