// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoNich, NoPart, Locked, NoBund, BundSchema, NoMedi, MediSchema, OutSchema, NoShow, Halted };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoNich, error.NoPart, error.NoShow => CF.usag, error.Locked, error.NoBund, error.BundSchema, error.NoMedi, error.MediSchema, error.OutSchema, error.Halted => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: dd-dupe-find help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.NoNich => .{ .what = "niche not in the config", .whyz = "--nich names a niche that nich_list in aa-conf-main.json does not have", .fixz = "add the niche to nich_list, or fix the id" },
error.NoPart => .{ .what = "partner folder not set", .whyz = "part_iden and part_fold are empty or bad in aa-conf-main.json", .fixz = "copy both values from the pb-prod-bund config" },
error.Locked => .{ .what = "another run is active", .whyz = "run-hash.lock or run-find.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.NoBund => .{ .what = "pb-prod-bund DB not found", .whyz = "pb-prod-bund-<niche>.db is missing in the partner folder, so there are no listings to compare", .fixz = "run: pb-prod-bund bund --nich <niche> --live" },
error.BundSchema => .{ .what = "pb-prod-bund DB has an unknown shape", .whyz = "table bund, bund_fild or evnt, or a needed column, is missing, or it is another niche's DB", .fixz = "update pb-prod-bund and dd-dupe-find to matching versions" },
error.NoMedi => .{ .what = "mb-medi-bund DB not found", .whyz = "mb-medi-bund-<niche>.db is missing, so there are no photo links to hash", .fixz = "run: mb-medi-bund link --nich <niche> --live" },
error.MediSchema => .{ .what = "mb-medi-bund DB has an unknown shape", .whyz = "table medi or a needed column is missing, or it is older than schema 2", .fixz = "run mb-medi-bund link --nich <niche> --live once, or update both apps" },
error.OutSchema => .{ .what = "output DB is not usable", .whyz = "it is not a dd-dupe-find DB, it is another niche's, or its schema is older or newer than this app", .fixz = "older (after an update): run find --nich <niche> --live once to upgrade it; otherwise move that file aside by hand and run find again" },
error.NoShow => .{ .what = "listing not found", .whyz = "no listing in this niche's DB has that id", .fixz = "copy the id from pb-prod-bund or show --json" },
error.Halted => .{ .what = "photo fetch stopped by the server", .whyz = "a rate limit (429), a login wall (401) or too many dead links in a row; nothing more was fetched", .fixz = "wait a few hours; see HOW-TO 'Photo links stop working'" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
