// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 1/2/4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoPart, error.NoNich, error.NoShow, error.AiOff => CF.usag, error.Locked, error.NoData, error.DataSchema, error.OutSchema => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: pi-prod-imgs help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above" },
error.NoPart => .{ .what = "partner folder not set", .whyz = "part_iden / part_fold are empty or bad", .fixz = "copy both values from the pd-prod-data config, or pass --pool" },
error.NoNich => .{ .what = "unknown niche", .whyz = "--nich is not in nich_list", .fixz = "run: pi-prod-imgs stat (it lists the niches)" },
error.NoShow => .{ .what = "car not found", .whyz = "no car has that code in the joined product DB", .fixz = "check the code (cars_XXXX_XXXX)" },
error.AiOff => .{ .what = "AI is off", .whyz = "ai_on is false, so a live look would judge nothing", .fixz = "set ai_on to true in aa-conf-main.json when you want AI to look at photos" },
error.Locked => .{ .what = "another run is active", .whyz = "run-look.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.NoData => .{ .what = "no joined product DB", .whyz = "the pd-prod-data DB of this partner and niche is missing", .fixz = "run pd-prod-data runz --nich <id> --live first, or check part_iden and part_fold" },
error.DataSchema => .{ .what = "the joined product DB lacks a needed table or column", .whyz = "one of its sources was missing at the last join, or the apps do not match", .fixz = "run pd-prod-data stat --nich <id>, fix the missing source, then pd-prod-data runz --nich <id> --live" },
error.OutSchema => .{ .what = "our DB is not usable", .whyz = "it is not a pi-prod-imgs DB, or its schema is newer than this app", .fixz = "update pi-prod-imgs, or move that file aside by hand" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
