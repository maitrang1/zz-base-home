// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoNich, NoPart, Locked, NoDupe, DupeSchema, NoBund, BundSchema, NoMedi, MediSchema, OutSchema, NoShow, PublFull, AiOff, CoveOff, BadLoca };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoNich, error.NoPart, error.NoShow, error.BadLoca => CF.usag, error.Locked, error.AiOff, error.CoveOff, error.NoDupe, error.DupeSchema, error.NoBund, error.BundSchema, error.NoMedi, error.MediSchema, error.OutSchema => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag, status or missing value", .fixz = "run: pm-prod-mast help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.BadLoca => .{ .what = "bad location list", .whyz = "loca-list.json in the partner's data folder is not {group id: {name, loca}}", .fixz = "fix the file (see CONFIG.md)" },
error.NoNich => .{ .what = "niche not in the config", .whyz = "--nich names a niche that nich_list in aa-conf-main.json does not have", .fixz = "add the niche to nich_list, or fix the id" },
error.NoPart => .{ .what = "partner folder not set", .whyz = "part_iden and part_fold are empty or bad in aa-conf-main.json", .fixz = "copy both values from the dd-dupe-find config" },
error.Locked => .{ .what = "another run is active", .whyz = "run-prod.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.NoDupe => .{ .what = "dd-dupe-find DB not found", .whyz = "dd-dupe-find-<niche>.db is missing in the partner folder, so there are no groups to read", .fixz = "run: dd-dupe-find find --nich <niche> --live" },
error.DupeSchema => .{ .what = "dd-dupe-find DB has an unknown shape", .whyz = "view clus_fina or a needed column is missing, or it is another niche's DB", .fixz = "update dd-dupe-find and pm-prod-mast to matching versions" },
error.NoBund => .{ .what = "pb-prod-bund DB not found", .whyz = "pb-prod-bund-<niche>.db is missing, so there is no post text or seller", .fixz = "run: pb-prod-bund bund --nich <niche> --live" },
error.BundSchema => .{ .what = "pb-prod-bund DB has an unknown shape", .whyz = "table bund or bund_fild, or a needed column, is missing, or it is another niche's DB", .fixz = "update pb-prod-bund and pm-prod-mast to matching versions" },
error.NoMedi => .{ .what = "mb-medi-bund DB not found", .whyz = "mb-medi-bund-<niche>.db is missing, so there are no photo links to record", .fixz = "run: mb-medi-bund link --nich <niche> --live" },
error.MediSchema => .{ .what = "mb-medi-bund DB has an unknown shape", .whyz = "view bund_medi or a needed column is missing, or it is older than schema 2", .fixz = "update mb-medi-bund and pm-prod-mast to matching versions" },
error.OutSchema => .{ .what = "output DB is not usable", .whyz = "it is not a pm-prod-mast DB, it is another niche's, or its schema is older or newer than this app", .fixz = "older (after an update): run impo --nich <niche> --live once to upgrade it; otherwise move that file aside by hand" },
error.NoShow => .{ .what = "product not found", .whyz = "no product in this niche's DB has that code, or the code has a typo (its check letter does not match)", .fixz = "copy the code from list or show --json" },
error.AiOff => .{ .what = "AI market price is off", .whyz = "quot_call.enab is false in aa-conf-main.json", .fixz = "set quot_call.enab to true (the AI uses the Claude Code CLI with web search)" },
error.CoveOff => .{ .what = "AI cover pick is off", .whyz = "cove_call.enab is false in aa-conf-main.json", .fixz = "set cove_call.enab to true (the AI uses the Claude Code CLI and reads the photo files); --pin needs no AI" },
error.PublFull => .{ .what = "no free public code", .whyz = "100 random public codes in a row were taken", .fixz = "report it: the niche has too many products for 8-letter codes" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
