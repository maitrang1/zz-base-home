// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors with what, why and fix text, and the exit code of each
// Flo: error value > exit code (2 usage, 4 blocked, 1 fail) > 3-part message
// I/O: error value (caller) > Mesg struct and exit code
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadFile, BadRowz, BadPlat, BadHand, BadText, BadNumb, BadCamp, BadDate, BadKind, BadStat, BadTmpl, BadMove, Frozen, NotReady, NotFound, Locked, FileClash, OutbClash, ClockBad, SqliOpen, SqliExec, SqliPrep, SqliBind, SqliStep };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: bf-kocz-brie help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadFile, error.BadRowz, error.BadPlat, error.BadHand, error.BadText, error.BadNumb, error.BadCamp, error.BadDate, error.BadKind, error.BadStat, error.BadTmpl, error.BadMove => CF.usag, error.Frozen, error.NotReady, error.Locked, error.FileClash, error.OutbClash => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: bf-kocz-brie help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.BadFile => .{ .what = "bad input file", .whyz = "missing, unreadable, too big, wrong format or an unknown column", .fixz = "check the path, --format csv|jsonl, impo_file_maxz and the column names in HOW-TO.md" },
error.BadRowz => .{ .what = "bad row", .whyz = "not valid CSV or JSONL: bad quote, too many columns, unknown key or not an object", .fixz = "fix that row (one row per line)" },
error.BadPlat => .{ .what = "bad platform", .whyz = "the platform is not in plat_list", .fixz = "use a name from plat_list, e.g. tiktok, or add it to plat_list" },
error.BadHand => .{ .what = "bad handle", .whyz = "empty, over 64 chars, or a char other than a-z 0-9 . _ -", .fixz = "pass the handle without spaces, e.g. shop.ngoc" },
error.BadText => .{ .what = "bad text", .whyz = "too long, control characters or not UTF-8", .fixz = "keep each text field under text_byte_maxz bytes of plain text" },
error.BadNumb => .{ .what = "bad number", .whyz = "not a whole number, negative or over its limit (fee_maxz, dlvr_maxz)", .fixz = "pass digits only (fee in whole dong), within the limits in CONFIG.md" },
error.BadKind => .{ .what = "bad deal kind", .whyz = "not one of once long amba rost", .fixz = "once = one-off post, long = long contract, amba = ambassador, rost = always-on roster" },
error.BadStat => .{ .what = "bad status", .whyz = "not one of draf redy sent sign canc", .fixz = "use --stat or --to with one of those words" },
error.BadTmpl => .{ .what = "bad template", .whyz = "a template name is not a-z 0-9 _ - (up to 24), or the text has an unknown or open {{slot}}", .fixz = "slots: plat hand camp kind star end fee dlvr post note" },
error.BadMove => .{ .what = "status move not allowed", .whyz = "the path is draf > redy (by make) > sent > sign; canc from draf, redy or sent", .fixz = "run: bf-kocz-brie view <plat:hand> to see where it is" },
error.Frozen => .{ .what = "brief is frozen", .whyz = "sent, signed and cancelled briefs never change", .fixz = "start a new campaign word for new terms" },
error.NotReady => .{ .what = "brief is not ready", .whyz = "it needs a start day and at least 1 deliverable", .fixz = "load the missing columns star and dlvr with impo" },
error.BadCamp => .{ .what = "bad campaign", .whyz = "empty, over 24 chars, or a char other than a-z 0-9 . _ -", .fixz = "use the same short campaign word as the deal, e.g. tet26" },
error.BadDate => .{ .what = "bad date", .whyz = "not YYYY-MM-DD from 2000 to 2100, or the end is before the start", .fixz = "pass like 2026-12-03" },
error.NotFound => .{ .what = "not found", .whyz = "no brief for that creator and campaign, or the template file is missing", .fixz = "find it with: bf-kocz-brie list" },
error.Locked => .{ .what = "another run is active", .whyz = "brie.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.FileClash => .{ .what = "db file clash", .whyz = "brie.db is not ours (wrong application id)", .fixz = "move it aside by hand, then rerun" },
error.OutbClash => .{ .what = "outbox file exists", .whyz = "outb never overwrites a file", .fixz = "wait one second and rerun, or move the old file aside" },
error.ClockBad => .{ .what = "clock out of range", .whyz = "system time is before 2026-01-01", .fixz = "set the system clock" },
error.SqliOpen => .{ .what = "db open failed", .whyz = "SQLite could not open brie.db", .fixz = "check the data folder and its rights" },
error.SqliExec => .{ .what = "db statement failed", .whyz = "SQLite refused a statement", .fixz = "rerun; if it repeats, copy brie.db aside and report it" },
error.SqliPrep => .{ .what = "db prepare failed", .whyz = "SQLite could not prepare a statement", .fixz = "rerun; if it repeats, report it" },
error.SqliBind => .{ .what = "db bind failed", .whyz = "a value did not fit the statement", .fixz = "rerun; if it repeats, report it" },
error.SqliStep => .{ .what = "db step failed", .whyz = "SQLite stopped while reading or writing", .fixz = "rerun; check the disk space" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "rerun; if it repeats, report it" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
