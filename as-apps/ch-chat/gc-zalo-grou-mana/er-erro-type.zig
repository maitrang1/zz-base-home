// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes and the 2-line what/why/fix text for gc-zalo-grou-mana
// Flo: error name > exit code (2 usage/input/state, 4 blocked, 1 fail) > message for stderr or --json
// I/O: anyerror (callers) > u8 exit code, Mesg
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadGidz, BadPidz, BadName, BadWhoz, BadAudi, BadWant, BadHave, BadText, BadRule, BadAcct, BadKind, BadTimz, BadWhen, BadDays, BadFile, BadLine, BadStat, NoGrup, NoItem, Clash, Locked, FileClash, ActBlock, ActFail, SqliOpen, SqliExec, SqliPrep, SqliBind, SqliStep };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: gc-zalo-grou-mana help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadGidz, error.BadPidz, error.BadName, error.BadWhoz, error.BadAudi, error.BadWant, error.BadHave, error.BadText, error.BadRule, error.BadAcct, error.BadKind, error.BadTimz, error.BadWhen, error.BadDays, error.BadFile, error.BadLine, error.BadStat, error.NoGrup, error.NoItem => CF.usag, error.Clash, error.Locked, error.FileClash, error.ActBlock => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: gc-zalo-grou-mana help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.BadGidz => .{ .what = "bad group id", .whyz = "empty, too long, or a char other than letters, digits . _ : @ + -", .fixz = "pass a short id like tho-hn" },
error.BadPidz => .{ .what = "bad post id", .whyz = "empty, too long, or a char other than letters, digits . _ : @ + -", .fixz = "pass a short id like p-2026-12-05" },
error.BadName => .{ .what = "bad group name", .whyz = "a new group needs --name (the name Zalo shows), one line, valid UTF-8, within name_byte_maxz", .fixz = "pass --name exactly as the group is called in Zalo" },
error.BadWhoz => .{ .what = "bad member", .whyz = "--who must be one line of valid UTF-8 within whoz_byte_maxz (the name or phone Zalo search finds)", .fixz = "pass --who as you would type it in Zalo search" },
error.BadAudi => .{ .what = "bad audience", .whyz = "audience must be cust, deal, work, repe or othr", .fixz = "pass --audi with one of those words" },
error.BadWant => .{ .what = "bad wish", .whyz = "--want must be in, out or depu", .fixz = "pass --want in, out or depu" },
error.BadHave => .{ .what = "bad known state", .whyz = "--have must be unkn, in, out or depu", .fixz = "pass --have with one of those words or leave it out" },
error.BadText => .{ .what = "bad post text", .whyz = "a post needs non-empty valid UTF-8 text within text_byte_maxz, not starting with --", .fixz = "pass a shorter --text; do not start it with --" },
error.BadRule => .{ .what = "bad rules text", .whyz = "rules must be valid UTF-8 within rule_byte_maxz, not starting with --", .fixz = "pass a shorter --rule; do not start it with --" },
error.BadAcct => .{ .what = "bad account id", .whyz = "a Zalo account id is a-z, 0-9 and dash, 1 to 16 chars", .fixz = "pass the id from za-zalo-webs secret" },
error.BadKind => .{ .what = "bad kind", .whyz = "mark takes drop or redo; list takes grup, memb, todo, wait, sent, fail or drop; stat takes actv or paus", .fixz = "pass the right word" },
error.BadTimz => .{ .what = "bad time", .whyz = "--at must be whole ms since 1970 (UTC), after 2026-01-01 and not more than 5 minutes ahead of now", .fixz = "pass a number like 1796000000000" },
error.BadWhen => .{ .what = "bad post time", .whyz = "--when must be whole ms since 1970 (UTC), after 2026-01-01 and within when_days_maxz days from now", .fixz = "pass a number like 1796000000000" },
error.BadDays => .{ .what = "bad days", .whyz = "--days must be 1 to 3650", .fixz = "pass a smaller whole number" },
error.BadFile => .{ .what = "bad load file", .whyz = "file missing or unreadable", .fixz = "check the path" },
error.BadLine => .{ .what = "bad line in the load file", .whyz = "a line is not one JSON object: {type:memb, gid, who, want, have?} or {type:post, pid, gid, text, when}", .fixz = "fix the line named above; nothing was written" },
error.BadStat => .{ .what = "wrong state", .whyz = "drop needs a waiting post; redo needs a failed post or a member with tries", .fixz = "check it with list or show, then retry" },
error.NoGrup => .{ .what = "no such group", .whyz = "no group has that id", .fixz = "add it with grup first, or check the id with list --kind grup" },
error.NoItem => .{ .what = "no such item", .whyz = "no post or member matches", .fixz = "check the id with list" },
error.Clash => .{ .what = "post id reused", .whyz = "the same post id came with different data", .fixz = "drop the old post and use a new post id, or send the same post again" },
error.Locked => .{ .what = "another run is active", .whyz = "grou.lock or push.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.FileClash => .{ .what = "database file clash", .whyz = "grou.db is not ours (wrong application id)", .fixz = "move it aside by hand, then rerun" },
error.ActBlock => .{ .what = "a tool blocked an action", .whyz = "sn-send-ledg or za-zalo-webs said blocked (guard, cap, halt, unsure send)", .fixz = "run that tool's status, fix the cause, push again later" },
error.ActFail => .{ .what = "an action failed", .whyz = "the tool did not start, timed out or said it failed", .fixz = "run the tool by hand to see why; after tryz_maxz tries a post turns fail" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
