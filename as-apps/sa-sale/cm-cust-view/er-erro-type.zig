// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, NoPart, Locked, NoMess, MessSchema, NoDire, DireSchema, OutSchema, NoShow };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoPart, error.NoShow => CF.usag, error.Locked, error.NoMess, error.MessSchema, error.NoDire, error.DireSchema, error.OutSchema => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: cm-cust-view help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.NoPart => .{ .what = "partner folder not set", .whyz = "part_iden and part_fold are empty or bad in aa-conf-main.json", .fixz = "copy both values from the za-zalo-mess config" },
error.Locked => .{ .what = "another run is active", .whyz = "run-cust.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" },
error.NoMess => .{ .what = "za-zalo-mess store not found", .whyz = "st-mess-rawz.db is missing in the partner folder", .fixz = "run za-zalo-mess first" },
error.MessSchema => .{ .what = "za-zalo-mess store has an unknown shape", .whyz = "its schema version is below 2 or a needed table is missing", .fixz = "update za-zalo-mess and cm-cust-view to matching versions" },
error.NoDire => .{ .what = "partner directory not found", .whyz = "dire_dbzz_* points to no pn-part-dire data.db", .fixz = "fix dire_dbzz_* or run pn-part-dire stat" },
error.DireSchema => .{ .what = "partner directory has an unknown shape", .whyz = "table part or a needed column is missing", .fixz = "update pn-part-dire and cm-cust-view to matching versions" },
error.OutSchema => .{ .what = "view DB is not usable", .whyz = "it is not a cm-cust-view DB, or its schema is newer than this app", .fixz = "update cm-cust-view, or move that file aside by hand" },
error.NoShow => .{ .what = "no such customer", .whyz = "the id is not in the last saved view", .fixz = "run: cm-cust-view list" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check stat" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
