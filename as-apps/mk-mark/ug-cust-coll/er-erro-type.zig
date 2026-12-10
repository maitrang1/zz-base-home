// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors with what, why and fix text, and the exit code of each
// Flo: error value > exit code (2 usage, 4 blocked, 1 fail) > 3-part message
// I/O: error value (caller) > Mesg struct and exit code
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadFile, BadRowz, BadChan, BadCont, BadCamp, BadAkin, BadScop, BadProof, BadPath, BadHash, BadRcod, BadText, BadNumb, BadKind, BadStat, BadSeen, BadRefz, BadRemo, BadPhas, NotFound, Clash, NotYet, Expired, Locked, FileClash, OutbClash, ClockBad, SqliOpen, SqliExec, SqliPrep, SqliBind, SqliStep };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: ug-cust-coll help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadFile, error.BadRowz, error.BadChan, error.BadCont, error.BadCamp, error.BadAkin, error.BadScop, error.BadProof, error.BadPath, error.BadHash, error.BadRcod, error.BadText, error.BadNumb, error.BadKind, error.BadStat, error.BadSeen, error.BadRefz, error.BadRemo, error.BadPhas => CF.usag, error.Clash, error.NotYet, error.Expired, error.Locked, error.FileClash, error.OutbClash => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: ug-cust-coll help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.BadFile => .{ .what = "bad input file", .whyz = "missing, unreadable, too big, wrong format or an unknown column", .fixz = "check the path, --format csv|jsonl, impo_file_maxz and the column names in HOW-TO.md" },
error.BadRowz => .{ .what = "bad row", .whyz = "not valid CSV or JSONL: bad quote, too many columns, unknown key or not an object", .fixz = "fix that row (one row per line)" },
error.BadText => .{ .what = "bad text", .whyz = "empty title, too long, control characters or not UTF-8", .fixz = "keep each text field under text_byte_maxz bytes of plain text" },
error.BadSeen => .{ .what = "bad date", .whyz = "not YYYY-MM-DD, an ISO UTC time or epoch milliseconds, or outside the allowed range", .fixz = "pass like 2027-12-03 or 2027-12-03T08:00:00Z; an end date must be in the future" },
error.BadCont => .{ .what = "bad contact", .whyz = "empty, over cont_maxz chars, or a char other than a-z 0-9 . _ - :", .fixz = "use the contact id from the partner or lead book, e.g. pn:123" },
error.BadCamp => .{ .what = "bad campaign", .whyz = "empty, over camp_maxz chars, or a char other than a-z 0-9 . _ -", .fixz = "use a short campaign name without spaces, e.g. tet-2027" },
error.BadAkin => .{ .what = "bad asset kind", .whyz = "not one of photo video text review", .fixz = "say what you ask for: photo, video, text or review" },
error.BadScop => .{ .what = "bad use scope", .whyz = "the scope is not in scop_list", .fixz = "use a name from scop_list, e.g. web" },
error.BadProof => .{ .what = "bad proof ref", .whyz = "empty, or not 1 to 80 chars of a-z 0-9 : . _ -", .fixz = "give the id of the written permission, e.g. the cn-cons-ledg record id" },
error.BadPath => .{ .what = "bad asset path", .whyz = "empty, too long, control characters or not UTF-8", .fixz = "give where the file is kept, within path_maxz bytes" },
error.BadHash => .{ .what = "bad file hash", .whyz = "not 64 hex characters", .fixz = "give the sha256 of the file in hex" },
error.BadRcod => .{ .what = "bad request code", .whyz = "empty, over 24 chars, or a char other than a-z 0-9 . _ -", .fixz = "copy the request code from list, e.g. ug12" },
error.Expired => .{ .what = "consent expired", .whyz = "the written permission ended before this step", .fixz = "ask the person again for a new permission" },
error.BadChan => .{ .what = "bad channel", .whyz = "the channel is not in chan_list", .fixz = "use a name from chan_list, e.g. tkvn" },
error.BadNumb => .{ .what = "bad number", .whyz = "not a whole number, negative or over its limit", .fixz = "pass digits only, within the limits in CONFIG.md" },
error.BadKind => .{ .what = "bad receipt kind", .whyz = "not one of okay fail", .fixz = "okay = the channel did it, fail = it refused" },
error.BadPhas => .{ .what = "bad phase", .whyz = "not one of send use stop", .fixz = "send = the ask went out, use = the asset went live, stop = it was taken down" },
error.BadStat => .{ .what = "bad status", .whyz = "not one of ask deny cons recv appr rjct revk wait", .fixz = "use one of those words" },
error.BadRefz => .{ .what = "bad receipt ref", .whyz = "empty, not 1 to 80 chars of a-z 0-9 : . _ -, or the same ref was already saved with another shop id", .fixz = "use a new ref per receipt, e.g. the adapter call id" },
error.BadRemo => .{ .what = "bad channel id", .whyz = "not 1 to 64 chars of a-z 0-9 : . _ -", .fixz = "copy the channel's own id as is" },
error.NotFound => .{ .what = "not found", .whyz = "no request has that id or code", .fixz = "find it with: ug-cust-coll list" },
error.Clash => .{ .what = "request clash", .whyz = "this step does not fit the request state, or the same contact, campaign and kind exist on another channel", .fixz = "check the state with view; revoke (retr) or ask again" },
error.NotYet => .{ .what = "step not reached", .whyz = "the request has not reached the state this step needs (consent before asset, asset before approval, approval before a use receipt)", .fixz = "do the earlier step first" },
error.Locked => .{ .what = "another run is active", .whyz = "ugcc.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.FileClash => .{ .what = "db file clash", .whyz = "ugcc.db is not ours (wrong application id)", .fixz = "move it aside by hand, then rerun" },
error.OutbClash => .{ .what = "outbox file exists", .whyz = "outb never overwrites a file", .fixz = "wait one second and rerun, or move the old file aside" },
error.ClockBad => .{ .what = "clock out of range", .whyz = "system time is before 2026-01-01", .fixz = "set the system clock" },
error.SqliOpen => .{ .what = "db open failed", .whyz = "SQLite could not open ugcc.db", .fixz = "check the data folder and its rights" },
error.SqliExec => .{ .what = "db statement failed", .whyz = "SQLite refused a statement", .fixz = "rerun; if it repeats, copy ugcc.db aside and report it" },
error.SqliPrep => .{ .what = "db prepare failed", .whyz = "SQLite could not prepare a statement", .fixz = "rerun; if it repeats, report it" },
error.SqliBind => .{ .what = "db bind failed", .whyz = "a value did not fit the statement", .fixz = "rerun; if it repeats, report it" },
error.SqliStep => .{ .what = "db step failed", .whyz = "SQLite stopped while reading or writing", .fixz = "rerun; check the disk space" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "rerun; if it repeats, report it" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
