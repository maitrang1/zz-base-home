// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors with what, why and fix text, and the exit code of each
// Flo: error value > exit code (2 usage, 4 blocked, 1 fail) > 3-part message
// I/O: error value (caller) > Mesg struct and exit code
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadFile, BadRowz, BadPlat, BadHand, BadText, BadNumb, BadCamp, BadKind, BadTier, BadTags, BadStat, BadDkin, BadDate, BadEvnt, BadLink, NotFound, Blocked, Locked, FileClash, OutbClash, ClockBad, SqliOpen, SqliExec, SqliPrep, SqliBind, SqliStep };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: ls-kocz-mast help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadFile, error.BadRowz, error.BadPlat, error.BadHand, error.BadText, error.BadNumb, error.BadCamp, error.BadKind, error.BadTier, error.BadTags, error.BadStat, error.BadDkin, error.BadDate, error.BadEvnt, error.BadLink => CF.usag, error.Blocked, error.Locked, error.FileClash, error.OutbClash => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: ls-kocz-mast help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.BadFile => .{ .what = "bad input file", .whyz = "missing, unreadable, too big, wrong format or an unknown column", .fixz = "check the path, --format csv|jsonl, impo_file_maxz and the column names in HOW-TO.md" },
error.BadRowz => .{ .what = "bad row", .whyz = "not valid CSV or JSONL: bad quote, too many columns, unknown key or not an object", .fixz = "fix that row (one row per line)" },
error.BadPlat => .{ .what = "bad platform", .whyz = "the platform is not in plat_list", .fixz = "use a name from plat_list, e.g. tiktok, or add it to plat_list" },
error.BadHand => .{ .what = "bad handle", .whyz = "empty, over 64 chars, or a char other than a-z 0-9 . _ -", .fixz = "pass the handle without spaces, e.g. shop.ngoc" },
error.BadText => .{ .what = "bad text", .whyz = "too long, control characters or not UTF-8", .fixz = "keep each text field under text_byte_maxz bytes of plain text" },
error.BadNumb => .{ .what = "bad number", .whyz = "not a whole number, negative or over its limit (fee_maxz, dlvr_maxz)", .fixz = "pass digits only, within the limits in CONFIG.md" },
error.BadCamp => .{ .what = "bad campaign", .whyz = "empty, over 24 chars, or a char other than a-z 0-9 . _ -", .fixz = "use a short campaign or contract word, e.g. tet26" },
error.BadKind => .{ .what = "bad creator kind", .whyz = "not one of koc kol expert celeb virtual", .fixz = "koc = small creator, kol = known name, expert = doctor, chef, architect, celeb = celebrity, virtual = AI or virtual" },
error.BadTier => .{ .what = "bad tier", .whyz = "not in tier_list", .fixz = "use a tier from tier_list, e.g. nano, or leave it empty" },
error.BadTags => .{ .what = "bad tags", .whyz = "over 8 tags, a tag over 16 chars, or a char other than a-z 0-9 _ -", .fixz = "separate tags with spaces, e.g. genz b2b" },
error.BadStat => .{ .what = "bad status", .whyz = "not one of pros shor cont nego actv paus done drop bloc", .fixz = "see the status list in HOW-TO.md" },
error.BadDkin => .{ .what = "bad deal kind", .whyz = "not one of once long amba rost", .fixz = "once = one-off post, long = long contract, amba = ambassador, rost = always-on roster" },
error.BadDate => .{ .what = "bad date", .whyz = "not YYYY-MM-DD from 2000 to 2100, or the end is before the start", .fixz = "pass like 2026-12-03" },
error.BadEvnt => .{ .what = "bad event line", .whyz = "not a JSON object with idkz, kind, plat, hand and timz", .fixz = "only feed outbox .ndj files of kf-kocz-find, sd-kocz-ship or cd-kocz-issu" },
error.BadLink => .{ .what = "bad link", .whyz = "not http:// or https://, over 300 chars, or has a space", .fixz = "paste the profile link as is, e.g. https://www.tiktok.com/@ann" },
error.NotFound => .{ .what = "not found", .whyz = "no creator has that id or plat:hand, or the folder or file is missing", .fixz = "find it with: ls-kocz-mast list" },
error.Blocked => .{ .what = "creator is blocked", .whyz = "bloc is final: no status change and no new deal", .fixz = "leave it, or add the creator again under another handle only if it is truly someone else" },
error.Locked => .{ .what = "another run is active", .whyz = "mast.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.FileClash => .{ .what = "db file clash", .whyz = "mast.db is not ours (wrong application id)", .fixz = "move it aside by hand, then rerun" },
error.OutbClash => .{ .what = "outbox file exists", .whyz = "outb never overwrites a file", .fixz = "wait one second and rerun, or move the old file aside" },
error.ClockBad => .{ .what = "clock out of range", .whyz = "system time is before 2026-01-01", .fixz = "set the system clock" },
error.SqliOpen => .{ .what = "db open failed", .whyz = "SQLite could not open mast.db", .fixz = "check the data folder and its rights" },
error.SqliExec => .{ .what = "db statement failed", .whyz = "SQLite refused a statement", .fixz = "rerun; if it repeats, copy mast.db aside and report it" },
error.SqliPrep => .{ .what = "db prepare failed", .whyz = "SQLite could not prepare a statement", .fixz = "rerun; if it repeats, report it" },
error.SqliBind => .{ .what = "db bind failed", .whyz = "a value did not fit the statement", .fixz = "rerun; if it repeats, report it" },
error.SqliStep => .{ .what = "db step failed", .whyz = "SQLite stopped while reading or writing", .fixz = "rerun; check the disk space" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "rerun; if it repeats, report it" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
