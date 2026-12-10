// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoNich, NoPart, Locked, NoSource, NoNiche, SrcSchema, SrcReset, OutSchema, CfgChanged, SegmLeak, NoBund };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoNich, error.NoPart, error.NoBund => CF.usag, error.Locked, error.NoSource, error.NoNiche, error.SrcSchema, error.SrcReset, error.OutSchema, error.CfgChanged => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: pb-prod-bund help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.NoNich => .{ .what = "niche not in the config", .whyz = "--nich names a niche that nich_list in aa-conf-main.json does not have", .fixz = "add the niche to nich_list, or fix the id" },
error.NoPart => .{ .what = "partner folder not set", .whyz = "part_iden and part_fold are empty or bad in aa-conf-main.json", .fixz = "copy both values from the za-zalo-mess config" },
error.Locked => .{ .what = "another run is active", .whyz = "run.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.NoSource => .{ .what = "Zalo store not found", .whyz = "st-mess-rawz.db cannot be opened read-only at the partner folder", .fixz = "run za-zalo-mess once on this PC, or check part_iden, part_fold and data_loca_*" },
error.NoNiche => .{ .what = "niche text DB not usable", .whyz = "te-text-clea-<niche>.db is missing, or has no table text, view extr_fina or cursor", .fixz = "run: vi-text-clea sync --nich <niche> --live (vi-text-clea 0.5.1 or newer)" },
error.SrcSchema => .{ .what = "Zalo store has an unknown schema", .whyz = "the store is not schema version 2 of za-zalo-mess", .fixz = "update za-zalo-mess and pb-prod-bund to matching versions" },
error.SrcReset => .{ .what = "a source was rebuilt", .whyz = "the niche text DB has new settings, or a source line number went below our cursor, so lines would be skipped", .fixz = "move our DB aside by hand, then run bund again to rebuild it from the first line" },
error.OutSchema => .{ .what = "output DB is not usable", .whyz = "it is not a pb-prod-bund DB, it is another niche's, or its cursor is damaged", .fixz = "move that file aside by hand and run bund again (a fresh DB starts at the first line)" },
error.CfgChanged => .{ .what = "settings changed since this DB was built", .whyz = "split timings or sold words differ, so old and new bundles would not match", .fixz = "put the old settings back, or move the old DB aside by hand and run bund again" },
error.SegmLeak => .{ .what = "split left a message unplaced", .whyz = "a settled message got no bundle, event or orphan (a bug); nothing was written", .fixz = "report it with the --json output; the run rolled back" },
error.NoBund => .{ .what = "bundle not found", .whyz = "no bundle in this niche's DB has that id", .fixz = "copy the id from bund --json or the bund table" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
