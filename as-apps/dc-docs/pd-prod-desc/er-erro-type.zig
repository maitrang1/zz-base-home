// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoNich, NoPart, Locked, NoProd, ProdSchema, OutSchema, NoShow, BadEdit, NoProm, NoJoin, NoSort };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoNich, error.NoPart, error.NoShow, error.BadEdit, error.NoProm => CF.usag, error.Locked, error.NoProd, error.ProdSchema, error.OutSchema, error.NoJoin, error.NoSort => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag, channel or missing value", .fixz = "run: pd-prod-desc help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.NoNich => .{ .what = "niche not in the config", .whyz = "--nich names a niche that nich_list in aa-conf-main.json does not have", .fixz = "add the niche to nich_list, or fix the id" },
error.NoPart => .{ .what = "partner folder not set", .whyz = "part_iden and part_fold are empty or bad in aa-conf-main.json", .fixz = "copy both values from the pm-prod-mast config" },
error.Locked => .{ .what = "another run is active", .whyz = "run-copy.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.NoProd => .{ .what = "pm-prod-mast DB not found", .whyz = "pm-prod-mast-<niche>.db is missing in the partner folder, so there are no products to write for", .fixz = "run: pm-prod-mast impo --nich <niche> --live" },
error.ProdSchema => .{ .what = "pm-prod-mast DB has an unknown shape", .whyz = "view prod_fina, table sigh or a needed column is missing, it is older than schema 2, or it is another niche's DB", .fixz = "update pm-prod-mast and pd-prod-desc to matching versions" },
error.OutSchema => .{ .what = "output DB is not usable", .whyz = "it is not a pd-prod-desc DB, it is another niche's, or its schema is newer than this app", .fixz = "update pd-prod-desc, or move that file aside by hand" },
error.NoShow => .{ .what = "product not found", .whyz = "no product with copy in this niche's DB has that code", .fixz = "copy the code from list or pm-prod-mast list" },
error.BadEdit => .{ .what = "bad desc-edit.json", .whyz = "the partner's hand-edit file cannot be read", .fixz = "fix the file named above (HOW-TO: Edit one partner's copy)" },
error.NoProm => .{ .what = "prompt file missing", .whyz = "tt-titl-rewr.txt or de-desc-rewr.txt is missing, empty or too big", .fixz = "restore it in the app folder, or turn rewr_call.enab off" },
error.NoJoin => .{ .what = "joined product DB not found", .whyz = "pd-prod-data-<niche>.db (table full_fina) is missing in scrb.pool's partner folder, or it is not readable", .fixz = "run: pd-prod-data, or fix scrb.pool in the partner file" },
error.NoSort => .{ .what = "partner's sort result not found", .whyz = "scrb.sort is on, but pp-prod-part-<niche>.db (view memb_fina) is missing in the partner folder", .fixz = "run: pp-prod-part runz --nich <niche> --live, or set scrb.sort false" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
