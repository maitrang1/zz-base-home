// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 1/2/4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoPart, error.NoPartConf, error.NoNich, error.NoCate, error.NoShow, error.NoBuild, error.NoCont, error.NoTail => CF.usag, error.Locked, error.NoPm, error.PmSchema, error.NoZalo, error.ZaloSchema, error.NoSpec, error.SpecSchema, error.OutSchema, error.NoCopy, error.CopySchema, error.NoBund, error.BundSchema => CF.bloc, else => CF.fail }; }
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
error.NoPm => .{ .what = "no product list", .whyz = "the pm-prod-mast DB of the pool and niche is missing", .fixz = "run pm-prod-mast impo first, or check pool_iden and pool_fold" },
error.PmSchema => .{ .what = "the pm-prod-mast DB has an unknown shape", .whyz = "view prod_fina, table sigh or a needed column is missing", .fixz = "update pm-prod-mast and pp-prod-part to matching versions" },
error.NoZalo => .{ .what = "no Zalo message DB", .whyz = "a category reads group names and za-zalo-mess has no DB for the pool", .fixz = "run za-zalo-mess first, or remove the group category" },
error.ZaloSchema => .{ .what = "the za-zalo-mess DB has an unknown shape", .whyz = "table thre or a needed column is missing", .fixz = "update pp-prod-part to match za-zalo-mess" },
error.NoSpec => .{ .what = "no spec sheet DB", .whyz = "a spec: category reads pt-prod-temp and its DB is missing", .fixz = "run pt-prod-temp first, or remove the spec: category" },
error.SpecSchema => .{ .what = "the pt-prod-temp DB has an unknown shape", .whyz = "table spec, spev or a needed column is missing", .fixz = "update pp-prod-part to match pt-prod-temp" },
error.OutSchema => .{ .what = "our DB is not usable", .whyz = "it is not a pp-prod-part DB, or its schema is newer than this app", .fixz = "update pp-prod-part, or move that file aside by hand" },
error.NoCont => .{ .what = "partner skipped: no contact", .whyz = "desc.contact is empty, and another number must not go on this partner's cars", .fixz = "set desc.contact in this partner's aa-conf-main.json" },
error.NoTail => .{ .what = "partner skipped: no closing part", .whyz = "desc.raw_tail is empty, so no phone would be added", .fixz = "set desc.raw_tail in this partner settings file" },
error.NoBund => .{ .what = "no bundle DB", .whyz = "the pb-prod-bund DB of the pool and niche is missing", .fixz = "run pb-prod-bund bund --nich <id> --live first" },
error.BundSchema => .{ .what = "the pb-prod-bund DB has an unknown shape", .whyz = "table bund_mess or a needed column is missing", .fixz = "update pp-prod-part to match pb-prod-bund" },
error.NoCopy => .{ .what = "no sale copy", .whyz = "the pd-prod-desc DB of the pool and niche is missing", .fixz = "run pd-prod-desc draf --nich <id> --live first" },
error.CopySchema => .{ .what = "the pd-prod-desc DB has an unknown shape", .whyz = "view copy_fina or a needed column is missing", .fixz = "update pp-prod-part to match pd-prod-desc" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
