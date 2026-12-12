// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoPart, NoNich, Locked, RfSchema, ScSchema, PmSchema, OutSchema, NoShow };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoPart, error.NoNich, error.NoShow => CF.usag, error.Locked, error.RfSchema, error.ScSchema, error.PmSchema, error.OutSchema => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: yt-vide-seoz help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.NoPart => .{ .what = "partner folder not set", .whyz = "part_iden and part_fold are empty or bad in aa-conf-main.json", .fixz = "copy both values from the pr-prod-rank config" },
error.NoNich => .{ .what = "unknown niche", .whyz = "--nich is missing or not in nich_list", .fixz = "run: yt-vide-seoz stat (it lists the niches)" },
error.Locked => .{ .what = "another run is active", .whyz = "run-seoz.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.RfSchema => .{ .what = "the pr-prod-rank DB has an unknown shape", .whyz = "view pick_fina or a needed column is missing", .fixz = "update pr-prod-rank and yt-vide-seoz to matching versions" },
error.ScSchema => .{ .what = "the de-desc-gene DB has an unknown shape", .whyz = "view copy_fina or a needed column is missing", .fixz = "update de-desc-gene and yt-vide-seoz to matching versions" },
error.PmSchema => .{ .what = "the pm-prod-mast DB has an unknown shape", .whyz = "view prod_fina or a needed column is missing", .fixz = "update pm-prod-mast and yt-vide-seoz to matching versions" },
error.OutSchema => .{ .what = "SEO DB is not usable", .whyz = "it is not a yt-vide-seoz DB, or its schema is newer than this app", .fixz = "update yt-vide-seoz, or move that file aside by hand" },
error.NoShow => .{ .what = "no SEO text for that code", .whyz = "show reads a saved row", .fixz = "run: yt-vide-seoz list --nich <id>" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
