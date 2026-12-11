// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoPart, NoNich, Locked, QpSchema, PmSchema, OutSchema, Unsure, NoShow };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoPart, error.NoNich, error.NoShow => CF.usag, error.Locked, error.QpSchema, error.PmSchema, error.OutSchema, error.Unsure => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: pp-post-send help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.NoPart => .{ .what = "partner folder not set", .whyz = "part_iden and part_fold are empty or bad in aa-conf-main.json", .fixz = "copy both values from the pq-prod-queu config" },
error.NoNich => .{ .what = "unknown niche", .whyz = "--nich is missing or not in nich_list", .fixz = "run: pp-post-send stat (it lists the niches)" },
error.Locked => .{ .what = "another run is active", .whyz = "run-send.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.QpSchema => .{ .what = "the pq-prod-queu DB has an unknown shape", .whyz = "view redy_fina or a needed column is missing", .fixz = "update pq-prod-queu and pp-post-send to matching versions" },
error.PmSchema => .{ .what = "the pm-prod-mast DB has an unknown shape", .whyz = "table prod or medi (or a needed column) is missing", .fixz = "update pm-prod-mast and pp-post-send to matching versions" },
error.OutSchema => .{ .what = "send ledger DB is not usable", .whyz = "it is not a pp-post-send DB, or its schema is newer than this app", .fixz = "update pp-post-send, or move that file aside by hand" },
error.Unsure => .{ .what = "a send is unsure", .whyz = "a post started and its result was never written (crash or kill); posting again could double-post", .fixz = "check the channel by hand, then: pp-post-send settle <code> --nich <id> --chan <c> --stat sent|fail --live" },
error.NoShow => .{ .what = "no unsure send with that code", .whyz = "settle only works on a pend row", .fixz = "run: pp-post-send list --nich <id> --stat pend" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
