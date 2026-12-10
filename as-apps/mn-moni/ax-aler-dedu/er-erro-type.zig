// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, Locked, NoBoard, BoardSchema, OutSchema, NoShow };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoShow => CF.usag, error.Locked, error.NoBoard, error.BoardSchema, error.OutSchema => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag, status or missing value", .fixz = "run: ax-aler-dedu help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.Locked => .{ .what = "another run is active", .whyz = "run-aler.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.NoBoard => .{ .what = "hb-apps-stat DB not found", .whyz = "hb_dbzz_* points at no file, so there are no events to read", .fixz = "run: hb-apps-stat runz --live, or fix hb_dbzz_wind / hb_dbzz_unix" },
error.BoardSchema => .{ .what = "hb-apps-stat DB has an unknown shape", .whyz = "table evnt is missing or the DB belongs to another app", .fixz = "update hb-apps-stat and ax-aler-dedu to matching versions" },
error.OutSchema => .{ .what = "alert DB is not usable", .whyz = "it is not an ax-aler-dedu DB, or its schema is newer than this app", .fixz = "update ax-aler-dedu, or move that file aside by hand" },
error.NoShow => .{ .what = "incident not found", .whyz = "no incident has that id", .fixz = "copy the id from list" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
