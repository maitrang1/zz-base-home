// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoPart, NoNich, Locked, NoSorc, SorcRead, PmSchema, OutSchema, NoCar, NoForm };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoPart, error.NoNich, error.NoCar => CF.usag, error.Locked, error.NoSorc, error.PmSchema, error.OutSchema, error.NoForm => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: pd-prod-data help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.NoPart => .{ .what = "partner folder not set", .whyz = "part_iden and part_fold are empty or bad in aa-conf-main.json", .fixz = "copy both values from the pm-prod-mast config" },
error.NoNich => .{ .what = "unknown niche", .whyz = "--nich is missing or not in nich_list", .fixz = "run: pd-prod-data stat (it lists the niches)" },
error.Locked => .{ .what = "another run is active", .whyz = "run-join.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.NoSorc => .{ .what = "the car database is missing", .whyz = "the pm source in sorc_list was not found", .fixz = "run pm-prod-mast impo for this partner first" },
error.SorcRead => .{ .what = "a source database cannot be read", .whyz = "it is damaged or in use for too long; the last joined copy is kept", .fixz = "run again; if it stays, check that app" },
error.PmSchema => .{ .what = "the pm-prod-mast DB has an unknown shape", .whyz = "view prod_fina or table medi is missing", .fixz = "update pm-prod-mast and pd-prod-data to matching versions" },
error.OutSchema => .{ .what = "joined DB is not usable", .whyz = "the file is an older pd-prod-data DB (a column is missing) or not one", .fixz = "run: pd-prod-data runz --nich <id> --live; if it stays, move that file aside by hand" },
error.NoCar => .{ .what = "car not found", .whyz = "no car for sale in the joined DB has that code", .fixz = "copy the code from list" },
error.NoForm => .{ .what = "no car facts yet", .whyz = "the joined DB is missing, or has no desc_form row for this car", .fixz = "run: pd-prod-desc draf --live, then pd-prod-data runz --live" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
