// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors with what, why and fix text, and the exit code of each
// Flo: error value > exit code (2 usage, 4 blocked, 1 fail) > 3-part message
// I/O: error value (caller) > Mesg struct and exit code
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadFile, BadRowz, BadShop, BadSkuz, BadText, BadNumb, BadTitl, BadPric, BadStoc, BadKind, BadStat, BadSeen, BadRefz, BadRemo, NotFound, Moved, Locked, FileClash, OutbClash, ClockBad, SqliOpen, SqliExec, SqliPrep, SqliBind, SqliStep };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: tk-prod-sync help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadFile, error.BadRowz, error.BadShop, error.BadSkuz, error.BadText, error.BadNumb, error.BadTitl, error.BadPric, error.BadStoc, error.BadKind, error.BadStat, error.BadSeen, error.BadRefz, error.BadRemo => CF.usag, error.Moved, error.Locked, error.FileClash, error.OutbClash => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: tk-prod-sync help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.BadFile => .{ .what = "bad input file", .whyz = "missing, unreadable, too big, wrong format or an unknown column", .fixz = "check the path, --format csv|jsonl, impo_file_maxz and the column names in HOW-TO.md" },
error.BadRowz => .{ .what = "bad row", .whyz = "not valid CSV or JSONL: bad quote, too many columns, unknown key or not an object", .fixz = "fix that row (one row per line)" },
error.BadText => .{ .what = "bad text", .whyz = "too long, control characters or not UTF-8", .fixz = "keep each text field under text_byte_maxz bytes of plain text" },
error.BadSeen => .{ .what = "bad date", .whyz = "not YYYY-MM-DD, an ISO UTC time or epoch milliseconds, or in the future", .fixz = "pass like 2026-12-03 or 2026-12-03T08:00:00Z" },
error.BadShop => .{ .what = "bad shop", .whyz = "the shop is not in shop_list", .fixz = "use a name from shop_list, e.g. tkvn" },
error.BadSkuz => .{ .what = "bad sku", .whyz = "empty, over skuz_maxz chars, or a char other than a-z 0-9 . _ -", .fixz = "use the product code without spaces, e.g. cars_k3m9_qxh7" },
error.BadTitl => .{ .what = "bad title", .whyz = "empty, over titl_maxz bytes, control characters or not UTF-8", .fixz = "write a plain title within titl_maxz bytes" },
error.BadPric => .{ .what = "bad price", .whyz = "not a whole number from 1 to pric_maxz (whole VND)", .fixz = "pass digits only, e.g. 150000" },
error.BadStoc => .{ .what = "bad stock", .whyz = "not a whole number from 0 to stoc_maxz", .fixz = "pass digits only, e.g. 5" },
error.BadNumb => .{ .what = "bad number", .whyz = "not a whole number, negative, over its limit, or a receipt version newer than the product", .fixz = "pass digits only, within the limits in CONFIG.md" },
error.BadKind => .{ .what = "bad receipt kind", .whyz = "not one of okay fail", .fixz = "okay = the shop took the push, fail = it refused" },
error.BadStat => .{ .what = "bad status", .whyz = "not one of live hide", .fixz = "use live or hide" },
error.BadRefz => .{ .what = "bad receipt ref", .whyz = "empty, not 1 to 80 chars of a-z 0-9 : . _ -, or the same kind and ref were already saved with other values", .fixz = "use a new ref per receipt, e.g. the adapter call id" },
error.BadRemo => .{ .what = "bad shop id", .whyz = "not 1 to 64 chars of a-z 0-9 : . _ -", .fixz = "copy the shop's product id as is" },
error.NotFound => .{ .what = "not found", .whyz = "no product has that id or sku", .fixz = "find it with: tk-prod-sync list" },
error.Moved => .{ .what = "sku is in another shop", .whyz = "this sku already belongs to a different shop", .fixz = "use a new sku, or hide the old product first" },
error.Locked => .{ .what = "another run is active", .whyz = "prod.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.FileClash => .{ .what = "db file clash", .whyz = "prod.db is not ours (wrong application id)", .fixz = "move it aside by hand, then rerun" },
error.OutbClash => .{ .what = "outbox file exists", .whyz = "outb never overwrites a file", .fixz = "wait one second and rerun, or move the old file aside" },
error.ClockBad => .{ .what = "clock out of range", .whyz = "system time is before 2026-01-01", .fixz = "set the system clock" },
error.SqliOpen => .{ .what = "db open failed", .whyz = "SQLite could not open prod.db", .fixz = "check the data folder and its rights" },
error.SqliExec => .{ .what = "db statement failed", .whyz = "SQLite refused a statement", .fixz = "rerun; if it repeats, copy prod.db aside and report it" },
error.SqliPrep => .{ .what = "db prepare failed", .whyz = "SQLite could not prepare a statement", .fixz = "rerun; if it repeats, report it" },
error.SqliBind => .{ .what = "db bind failed", .whyz = "a value did not fit the statement", .fixz = "rerun; if it repeats, report it" },
error.SqliStep => .{ .what = "db step failed", .whyz = "SQLite stopped while reading or writing", .fixz = "rerun; check the disk space" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "rerun; if it repeats, report it" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
