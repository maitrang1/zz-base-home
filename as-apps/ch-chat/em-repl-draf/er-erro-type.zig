// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadChan, BadKind, BadStar, BadText, BadCtxz, BadDraf, BadOwnr, BadEvid, BadCidz, BadTimz, BadDays, BadFile, BadLine, BadStat, NoItem, Clash, Locked, FileClash, AiOff, CapHit, AiFail, SqliOpen, SqliExec, SqliPrep, SqliBind, SqliStep };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: em-repl-draf help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadChan, error.BadKind, error.BadStar, error.BadText, error.BadCtxz, error.BadDraf, error.BadOwnr, error.BadEvid, error.BadCidz, error.BadTimz, error.BadDays, error.BadFile, error.BadLine, error.BadStat, error.NoItem => CF.usag, error.Clash, error.Locked, error.FileClash, error.AiOff, error.CapHit => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: em-repl-draf help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.BadChan => .{ .what = "bad channel", .whyz = "chat channels are msgr, zalo, site, mail; review channels are gbiz, fbpg, shop", .fixz = "use a channel that fits the kind" },
error.BadKind => .{ .what = "bad kind", .whyz = "kind must be chat or revi (add) or sent or drop (mark)", .fixz = "pass the right --kind word" },
error.BadStar => .{ .what = "bad star rating", .whyz = "a review needs --star 1 to 5; a chat takes no star", .fixz = "pass --star 1-5 on revi only" },
error.BadText => .{ .what = "bad text", .whyz = "a chat needs text; text must be valid UTF-8 and fit text_byte_maxz", .fixz = "pass --text, shorter than the limit" },
error.BadCtxz => .{ .what = "bad context", .whyz = "context must be valid UTF-8 and fit ctxz_byte_maxz", .fixz = "pass a shorter --ctx" },
error.BadDraf => .{ .what = "bad draft", .whyz = "a draft must be non-empty valid UTF-8 and fit draf_byte_maxz", .fixz = "pass a shorter --text" },
error.BadOwnr => .{ .what = "bad owner", .whyz = "mark needs --owner (who sent or dropped it), within ownr_byte_maxz", .fixz = "pass --owner <name>" },
error.BadEvid => .{ .what = "bad event id", .whyz = "empty, too long, or a char other than letters, digits . _ : -", .fixz = "pass the message or review id as it came" },
error.BadCidz => .{ .what = "bad chat id", .whyz = "empty, too long, or a char other than letters, digits . _ : -", .fixz = "pass the contact, thread or reviewer id as it came" },
error.BadTimz => .{ .what = "bad time", .whyz = "a time must be whole ms since 1970 (UTC), after 2026-01-01 and not more than 5 minutes ahead of now", .fixz = "pass a number like 1796000000000" },
error.BadDays => .{ .what = "bad days", .whyz = "--days must be 1 to 3650", .fixz = "pass a smaller whole number" },
error.BadFile => .{ .what = "bad load file", .whyz = "file missing or unreadable", .fixz = "check the path" },
error.BadLine => .{ .what = "bad line in the load file", .whyz = "a line is not one JSON object with evid, kind, chan, cid, at (and text, star, ctx as the kind needs)", .fixz = "fix the line named above; nothing was written" },
error.BadStat => .{ .what = "wrong item state", .whyz = "edit and mark need a new or draf item; list takes new, draf, sent, drop or late", .fixz = "check the item with show, then retry" },
error.NoItem => .{ .what = "no such item", .whyz = "no item has that event id", .fixz = "check the id with list" },
error.Clash => .{ .what = "event id reused", .whyz = "the same event id came with different data", .fixz = "use a new event id, or send the same item again" },
error.Locked => .{ .what = "another run is active", .whyz = "repl.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.FileClash => .{ .what = "database file clash", .whyz = "repl.db is not ours (wrong application id)", .fixz = "move it aside by hand, then rerun" },
error.AiOff => .{ .what = "AI drafting is off", .whyz = "smar_mode_enab is false in aa-conf-main.json", .fixz = "turn it on in the config, or write the draft with edit" },
error.CapHit => .{ .what = "daily AI cap reached", .whyz = "today's AI attempts reached smar_call_dayz", .fixz = "wait until tomorrow (UTC), raise the cap, or write drafts with edit" },
error.AiFail => .{ .what = "an AI draft failed", .whyz = "no AI tool gave a usable draft (missing tool, timeout, empty, too long, banned word)", .fixz = "check the tool runs by hand, or write the draft with edit" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check status" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
