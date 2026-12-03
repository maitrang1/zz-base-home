// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors with what, why and fix text, and the exit code of each
// Flo: error value > exit code (2 usage, 4 blocked, 1 fail) > 3-part message
// I/O: error value (caller) > Mesg struct and exit code
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadFile, BadRowz, BadPlat, BadHand, BadText, BadNumb, BadSkuz, BadPhon, BadCarr, BadTrak, BadStat, BadSeen, BadRefz, NotFound, BadMove, Needs, Cool, Capz, Locked, FileClash, OutbClash, ClockBad, SqliOpen, SqliExec, SqliPrep, SqliBind, SqliStep };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: sd-kocz-ship help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadFile, error.BadRowz, error.BadPlat, error.BadHand, error.BadText, error.BadNumb, error.BadSkuz, error.BadPhon, error.BadCarr, error.BadTrak, error.BadStat, error.BadSeen, error.BadRefz => CF.usag, error.BadMove, error.Needs, error.Cool, error.Capz, error.Locked, error.FileClash, error.OutbClash => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: sd-kocz-ship help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.BadFile => .{ .what = "bad input file", .whyz = "missing, unreadable, too big, wrong format or an unknown column", .fixz = "check the path, --format csv|jsonl, impo_file_maxz and the column names in HOW-TO.md" },
error.BadRowz => .{ .what = "bad row", .whyz = "not valid CSV or JSONL: bad quote, too many columns, unknown key or not an object", .fixz = "fix that row (one row per line)" },
error.BadPlat => .{ .what = "bad platform", .whyz = "the platform is not in plat_list", .fixz = "use a name from plat_list, e.g. tiktok" },
error.BadHand => .{ .what = "bad handle", .whyz = "empty, over 64 chars, or a char other than a-z 0-9 . _ -", .fixz = "pass the handle without spaces, e.g. shop.ngoc" },
error.BadText => .{ .what = "bad text", .whyz = "too long, control characters or not UTF-8", .fixz = "keep each text field under text_byte_maxz bytes of plain text" },
error.BadNumb => .{ .what = "bad number", .whyz = "not a whole number, negative, over its limit (qtyz_maxz, cost_maxz) or zero where one or more is needed", .fixz = "pass digits only, within the limits in CONFIG.md" },
error.BadSkuz => .{ .what = "bad sku", .whyz = "empty, over 32 chars, or a char other than a-z 0-9 . _ -", .fixz = "use a short product code, e.g. serum-30ml" },
error.BadPhon => .{ .what = "bad phone number", .whyz = "not 8 to 15 digits (with an optional leading + and spaces, dots, dashes or brackets)", .fixz = "pass like +84 901 234 567 or 0901234567" },
error.BadCarr => .{ .what = "bad carrier", .whyz = "the carrier is not in carr_list", .fixz = "use a name from carr_list, e.g. ghn, or add it to the config" },
error.BadTrak => .{ .what = "bad tracking code", .whyz = "not 4 to 40 chars of letters, digits or -", .fixz = "copy the code from the carrier receipt" },
error.BadStat => .{ .what = "bad status", .whyz = "not one of new pack ship dlvd canc retn lost", .fixz = "use one of those words" },
error.BadSeen => .{ .what = "bad date", .whyz = "not YYYY-MM-DD, an ISO UTC time or epoch milliseconds, or in the future", .fixz = "pass like 2026-12-03 or 2026-12-03T08:00:00Z" },
error.BadRefz => .{ .what = "bad order ref", .whyz = "not 1 to 80 chars of a-z 0-9 : . _ -", .fixz = "leave it empty to get plat:hand:sku:rond" },
error.NotFound => .{ .what = "not found", .whyz = "no order has that id or ref", .fixz = "find it with: sd-kocz-ship list" },
error.BadMove => .{ .what = "move not allowed", .whyz = "that status change is not on the path new > pack > ship > dlvd (canc from new or pack, retn or lost from ship)", .fixz = "see the path in HOW-TO.md; a finished order cannot change" },
error.Needs => .{ .what = "order is not ready for that step", .whyz = "pack needs recipient name, phone and address; ship needs carrier and tracking code", .fixz = "fill them in (move --carr --trak, or fix the import file) and run again" },
error.Cool => .{ .what = "sample refused: cooldown", .whyz = "this creator already has an order for that sku inside cool_days", .fixz = "wait, cancel the old order, or set cool_days lower" },
error.Capz => .{ .what = "sample refused: daily cap", .whyz = "orde_dayz_maxz new orders were already made today (UTC)", .fixz = "run again tomorrow or raise orde_dayz_maxz" },
error.Locked => .{ .what = "another run is active", .whyz = "ship.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.FileClash => .{ .what = "db file clash", .whyz = "ship.db is not ours (wrong application id)", .fixz = "move it aside by hand, then rerun" },
error.OutbClash => .{ .what = "outbox file exists", .whyz = "outb never overwrites a file", .fixz = "wait one second and rerun, or move the old file aside" },
error.ClockBad => .{ .what = "clock out of range", .whyz = "system time is before 2026-01-01", .fixz = "set the system clock" },
error.SqliOpen => .{ .what = "db open failed", .whyz = "SQLite could not open ship.db", .fixz = "check the data folder and its rights" },
error.SqliExec => .{ .what = "db statement failed", .whyz = "SQLite refused a statement", .fixz = "rerun; if it repeats, copy ship.db aside and report it" },
error.SqliPrep => .{ .what = "db prepare failed", .whyz = "SQLite could not prepare a statement", .fixz = "rerun; if it repeats, report it" },
error.SqliBind => .{ .what = "db bind failed", .whyz = "a value did not fit the statement", .fixz = "rerun; if it repeats, report it" },
error.SqliStep => .{ .what = "db step failed", .whyz = "SQLite stopped while reading or writing", .fixz = "rerun; check the disk space" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "rerun; if it repeats, report it" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
