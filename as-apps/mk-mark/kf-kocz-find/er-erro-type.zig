// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadFile, BadRowz, BadBrie, BadPlat, BadHand, BadText, BadNumb, BadSeen, NotFound, NoBrie, Locked, FileClash, OutbClash, ClockBad, SqliOpen, SqliExec, SqliPrep, SqliBind, SqliStep };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: kf-kocz-find help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadFile, error.BadRowz, error.BadBrie, error.BadPlat, error.BadHand, error.BadText, error.BadNumb, error.BadSeen => CF.usag, error.NoBrie, error.Locked, error.FileClash, error.OutbClash => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: kf-kocz-find help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.BadFile => .{ .what = "bad input file", .whyz = "missing, unreadable, too big, wrong format or an unknown column", .fixz = "check the path, --format csv|jsonl, impo_file_maxz and the column names in CONFIG.md" },
error.BadRowz => .{ .what = "bad row", .whyz = "not valid CSV or JSONL: bad quote, too many columns, unknown key or not an object", .fixz = "fix that row (one row per line)" },
error.BadBrie => .{ .what = "bad brief", .whyz = "not a JSON object, an unknown key, a bad name, empty niche list or weights not summing to 100", .fixz = "see the brief keys in CONFIG.md" },
error.BadPlat => .{ .what = "bad platform", .whyz = "the platform is not in plat_list", .fixz = "use a name from plat_list, e.g. tiktok" },
error.BadHand => .{ .what = "bad handle", .whyz = "empty, over 64 chars, or a char other than a-z 0-9 . _ -", .fixz = "pass the handle without spaces, e.g. shop.ngoc" },
error.BadText => .{ .what = "bad text", .whyz = "too long, control characters or not UTF-8", .fixz = "keep each text field under text_byte_maxz bytes of plain text" },
error.BadNumb => .{ .what = "bad number", .whyz = "not a whole number, negative, too big, or a percent over 100", .fixz = "pass digits only; leave the cell empty when unknown" },
error.BadSeen => .{ .what = "bad seen date", .whyz = "not YYYY-MM-DD, an ISO UTC time or epoch milliseconds", .fixz = "pass like 2026-12-03 or 2026-12-03T08:00:00Z" },
error.NotFound => .{ .what = "not found", .whyz = "no creator or score row matches that plat:hand and brief", .fixz = "check it with: kf-kocz-find list --brief <name>" },
error.NoBrie => .{ .what = "brief missing", .whyz = "no brief has that name", .fixz = "load it first: kf-kocz-find brie <file.json> --live" },
error.Locked => .{ .what = "another run is active", .whyz = "find.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.FileClash => .{ .what = "db file clash", .whyz = "find.db is not ours (wrong application id)", .fixz = "move it aside by hand, then rerun" },
error.OutbClash => .{ .what = "outbox file exists", .whyz = "outb never overwrites a file", .fixz = "wait one second and rerun, or move the old file aside" },
error.ClockBad => .{ .what = "clock out of range", .whyz = "system time is before 2026-01-01", .fixz = "set the system clock" },
error.SqliOpen => .{ .what = "db open failed", .whyz = "SQLite could not open find.db", .fixz = "check the data folder and its rights" },
error.SqliExec => .{ .what = "db statement failed", .whyz = "SQLite refused a statement", .fixz = "rerun; if it repeats, copy find.db aside and report it" },
error.SqliPrep => .{ .what = "db prepare failed", .whyz = "SQLite could not prepare a statement", .fixz = "rerun; if it repeats, report it" },
error.SqliBind => .{ .what = "db bind failed", .whyz = "a value did not fit the statement", .fixz = "rerun; if it repeats, report it" },
error.SqliStep => .{ .what = "db step failed", .whyz = "SQLite stopped while reading or writing", .fixz = "rerun; check the disk space" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "rerun; if it repeats, report it" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
