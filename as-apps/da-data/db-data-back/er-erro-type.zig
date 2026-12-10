// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, Locked, NoTena, NoTrash, OutSchema };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig => CF.usag, error.Locked, error.NoTena, error.NoTrash, error.OutSchema => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: db-data-back help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.Locked => .{ .what = "another run is active", .whyz = "run-back.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.NoTena => .{ .what = "data root not found", .whyz = "tena_root_* points to a folder that does not exist", .fixz = "fix tena_root_* in aa-conf-main.json" },
error.NoTrash => .{ .what = "trash folder not found", .whyz = "trsh_dirz_* points to a folder that does not exist (the one zz-dele-auto in the repo)", .fixz = "fix trsh_dirz_* in aa-conf-main.json; this app never creates it" },
error.OutSchema => .{ .what = "backup log DB is not usable", .whyz = "it is not an db-data-back DB, or its schema is newer than this app", .fixz = "update db-data-back, or move that file aside by hand" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
