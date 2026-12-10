// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoNich, NoPart, Locked, NoBund, BundSchema, NoSource, SrcSchema, OutSchema, NoShow, Halted };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoNich, error.NoPart, error.NoShow => CF.usag, error.Locked, error.NoBund, error.BundSchema, error.NoSource, error.SrcSchema, error.OutSchema, error.Halted => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: mb-medi-bund help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.NoNich => .{ .what = "niche not in the config", .whyz = "--nich names a niche that nich_list in aa-conf-main.json does not have", .fixz = "add the niche id to nich_list, or fix the id" },
error.NoPart => .{ .what = "partner folder not set", .whyz = "part_iden and part_fold are empty or bad in aa-conf-main.json", .fixz = "copy both values from the pb-prod-bund config" },
error.Locked => .{ .what = "another run of this command is active", .whyz = "run-link.lock or run-copy.lock (copy and dele share it) in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.NoBund => .{ .what = "pb-prod-bund DB not found", .whyz = "pb-prod-bund-<niche>.db is missing in the partner folder, so there are no bundles to attach media to", .fixz = "build pb-prod-bund and run: pb-prod-bund bund --nich <niche> --live" },
error.BundSchema => .{ .what = "pb-prod-bund DB has an unknown shape", .whyz = "table bund or bund_mess, or a needed column, is missing", .fixz = "update pb-prod-bund and mb-medi-bund to matching versions" },
error.NoSource => .{ .what = "Zalo store not found", .whyz = "st-mess-rawz.db cannot be opened read-only at the partner folder", .fixz = "run za-zalo-mess once on this PC, or check part_iden, part_fold and data_loca_*" },
error.SrcSchema => .{ .what = "Zalo store has an unknown schema", .whyz = "the store is not schema version 2 of za-zalo-mess", .fixz = "update za-zalo-mess and mb-medi-bund to matching versions" },
error.OutSchema => .{ .what = "output DB is not usable", .whyz = "it is not an mb-medi-bund DB, it is another niche's, or its schema is older or newer than this app", .fixz = "older (after an update): run link --nich <niche> --live once to upgrade it; otherwise move that file aside by hand and run link again" },
error.NoShow => .{ .what = "bundle not found", .whyz = "no bundle in this niche's DB has that id", .fixz = "copy the id from pb-prod-bund or show --json" },
error.Halted => .{ .what = "copy stopped by the server", .whyz = "a rate limit (429), a login wall (401) or too many dead links in a row; nothing more was fetched", .fixz = "wait a few hours; if links need a login, see HOW-TO 'Links stop working'" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
