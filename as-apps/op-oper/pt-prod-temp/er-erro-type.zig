// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoNich, NoShow, NoSpec, NoFile, BadSpec, OutSchema, Locked, AiOff, NoDdzz };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoNich, error.NoShow, error.NoSpec, error.NoFile, error.BadSpec => CF.usag, error.OutSchema, error.Locked, error.AiOff, error.NoDdzz => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: pt-prod-temp help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.NoNich => .{ .what = "niche not in the config", .whyz = "--nich names a niche that nich_list in aa-conf-main.json does not have", .fixz = "add the niche to nich_list, or fix the id" },
error.NoShow => .{ .what = "item not found", .whyz = "no item in this niche's DB has that id", .fixz = "copy the id from stat or show --json (like old-00000038)" },
error.OutSchema => .{ .what = "niche DB is not usable", .whyz = "it is not a pt-prod-temp DB, or its schema is newer than this app", .fixz = "move that file aside by hand, or use the pt-prod-temp version that made it" },
error.NoSpec => .{ .what = "spec sheet not found", .whyz = "no live sheet has that key", .fixz = "copy the key from spec list (brand|model|trim|year, like mazda|cx5|base|2023)" },
error.NoFile => .{ .what = "file not found", .whyz = "the file given to spec load does not exist", .fixz = "copy the full path of the JSON file" },
error.BadSpec => .{ .what = "not a sheet file", .whyz = "spec load needs a JSON array of sheets (brand, model, trim, year, spec, source)", .fixz = "see HOW-TO.md, spec load" },
error.Locked => .{ .what = "another run is active", .whyz = "run-writ.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.AiOff => .{ .what = "the AI step is off", .whyz = "spec_call.enab is false in aa-conf-main.json", .fixz = "set spec_call.enab to true (owner choice), then run spec find again" },
error.NoDdzz => .{ .what = "a dd-dupe-find DB is not usable", .whyz = "it has no clus_fina view or cannot be read", .fixz = "run dd-dupe-find for that partner first, or fix part_list" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
