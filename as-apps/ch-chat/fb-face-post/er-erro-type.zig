// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error > exit code 0-4 > 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoPart, BadText, BadMedia, BadList, NoGrou, NoPage, BadCar, Locked, OutSchema, Unsure, NoShow, CarsTool, CarsJson };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoPart, error.BadText, error.BadMedia, error.BadList, error.NoGrou, error.NoPage, error.NoShow, error.BadCar => CF.usag, error.Locked, error.OutSchema, error.Unsure => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: fb-face-post help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.NoPart => .{ .what = "unknown partner", .whyz = "--part is not in part_list", .fixz = "add the partner to part_list in aa-conf-main.json" },
error.BadText => .{ .what = "bad text, title or price", .whyz = "missing, empty, too long, not UTF-8 or not a whole price", .fixz = "see the line above and CONFIG.md" },
error.BadMedia => .{ .what = "bad media", .whyz = "a file is missing, too big, of a wrong type, or there are too many", .fixz = "see the line above; jpg jpeg png gif mp4 mov" },
error.BadList => .{ .what = "bad group list", .whyz = "grou-list.json is not a list of {url, name, tags, regi}", .fixz = "fix the file (see CONFIG.md)" },
error.NoGrou => .{ .what = "no group to use", .whyz = "no group list, or no group matches --tag", .fixz = "add groups to grou-list.json in the partner data folder" },
error.NoPage => .{ .what = "no page address", .whyz = "no --url and no page_url for this partner", .fixz = "pass --url https://www.facebook.com/<page>" },
error.BadCar => .{ .what = "bad car file", .whyz = "a value is missing or is not an option of the vehicle form", .fixz = "see the line above and HOW-TO.md" },
error.Locked => .{ .what = "another run is active", .whyz = "run-post.lock is held by a live process", .fixz = "wait for that run to end, then run again" },
error.OutSchema => .{ .what = "post ledger is not usable", .whyz = "it is not a fb-face-post DB, or newer than this app", .fixz = "update fb-face-post, or move that file aside by hand" },
error.Unsure => .{ .what = "a post is unsure", .whyz = "a post started and its result is unknown; posting again could double-post", .fixz = "check Facebook, then: fb-face-post settle <key> --part <id> --stat sent|fail --live" },
error.NoShow => .{ .what = "no unsure post with that key", .whyz = "settle only works on a pend row", .fixz = "run: fb-face-post list --part <id> --stat pend" },
error.CarsTool, error.CarsJson => .{ .what = "cars could not read pd-prod-data", .whyz = "it did not start, failed, or gave output this app cannot read", .fixz = "build pd-prod-data or fix pdzz_exez_*; run it with --json to see its answer" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check status" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
