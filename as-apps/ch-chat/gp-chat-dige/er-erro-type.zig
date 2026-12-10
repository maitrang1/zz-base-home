// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoPart, Locked, NoMess, MessSchema, OutSchema, NoShow };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoPart, error.NoShow => CF.usag, error.Locked, error.NoMess, error.MessSchema, error.OutSchema => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag, day or missing value", .fixz = "run: gp-chat-dige help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.NoPart => .{ .what = "partner folder not set", .whyz = "part_iden and part_fold are empty or bad in aa-conf-main.json", .fixz = "copy both values from the za-zalo-mess config" },
error.Locked => .{ .what = "another run is active", .whyz = "run-dige.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.NoMess => .{ .what = "za-zalo-mess store not found", .whyz = "st-mess-rawz.db is missing in the partner folder, so there is no chat to read", .fixz = "run za-zalo-mess first (watch or backfill)" },
error.MessSchema => .{ .what = "za-zalo-mess store has an unknown shape", .whyz = "its schema version is below 2 or a needed table is missing", .fixz = "update za-zalo-mess and gp-chat-dige to matching versions" },
error.OutSchema => .{ .what = "digest DB is not usable", .whyz = "it is not a gp-chat-dige DB, or its schema is newer than this app", .fixz = "update gp-chat-dige, or move that file aside by hand" },
error.NoShow => .{ .what = "no digest for that day", .whyz = "the day was never digested live, or no group was busy", .fixz = "run: gp-chat-dige dige --day <day> --live" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
