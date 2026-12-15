// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 1/2/4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoPart, error.NoPartConf, error.NoNich, error.NoCate, error.NoShow, error.NoBuild, error.NoCont, error.NoTail => CF.usag, error.Locked, error.NoData, error.DataSchema, error.OutSchema => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: pp-prod-part help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json (or --part/--fold) has a bad or unknown value", .fixz = "fix the key named above" },
error.NoPart => .{ .what = "partner folder not set", .whyz = "part_iden / part_fold (or pool_iden / pool_fold) are empty or bad", .fixz = "copy both values from the pm-prod-mast config, or pass --part and --fold" },
error.NoPartConf => .{ .what = "this partner has no settings file", .whyz = "another partner needs its own categories, so nothing is shown by default", .fixz = "add the file named above (see HOW-TO)" },
error.NoNich => .{ .what = "unknown niche", .whyz = "--nich is not in nich_list", .fixz = "run: pp-prod-part stat (it lists the niches)" },
error.NoCate => .{ .what = "unknown category", .whyz = "--cate is not in this niche's cate_list", .fixz = "add it to aa-conf-main.json or check the spelling" },
error.NoShow => .{ .what = "product not found", .whyz = "no saved category row has that code", .fixz = "check the code, or run: pp-prod-part runz --live" },
error.NoBuild => .{ .what = "nothing saved yet", .whyz = "this partner and niche has no saved result", .fixz = "run: pp-prod-part runz --nich <id> --live" },
error.Locked => .{ .what = "another run is active", .whyz = "run-part.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.NoData => .{ .what = "no joined product DB", .whyz = "the pd-prod-data DB of the pool and niche is missing", .fixz = "run pd-prod-data runz --nich <id> --live first, or check pool_iden and pool_fold" },
error.DataSchema => .{ .what = "the joined product DB lacks a needed table or column", .whyz = "one of its sources was missing at the last join, or the apps do not match", .fixz = "run pd-prod-data stat --nich <id>, fix the missing source, then pd-prod-data runz --nich <id> --live" },
error.OutSchema => .{ .what = "our DB is not usable", .whyz = "it is not a pp-prod-part DB, or its schema is newer than this app", .fixz = "update pp-prod-part, or move that file aside by hand" },
error.NoCont => .{ .what = "partner skipped: no contact", .whyz = "desc.contact is empty, and another number must not go on this partner's cars", .fixz = "set desc.contact in this partner's aa-conf-main.json" },
error.NoTail => .{ .what = "partner skipped: no closing part", .whyz = "desc.raw_tail is empty, so no phone would be added", .fixz = "set desc.raw_tail in this partner settings file" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
