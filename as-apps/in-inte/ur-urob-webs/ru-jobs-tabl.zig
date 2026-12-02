// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job catalog as data: joins the row files, finds a job by name
// Flo: rows (account, services) > one JOBS array > find by name > the runner turns rows into flow steps
// I/O: none (constants) > Job rows (find by name, list for `ur-urob-webs jobs`)
// ===================================================================
const std = @import("std"); const typz = @import("ru-jobs-type.zig"); const acct = @import("ru-jobs-rows-acct.zig"); const mons = @import("ru-jobs-rows-mons.zig"); const alrt = @import("ru-jobs-rows-alrt.zig");
pub const Risk = typz.Risk; pub const Host = typz.Host; pub const Arg = typz.Arg; pub const T = typz.T; pub const Job = typz.Job;
pub const JOBS = acct.ROWS ++ mons.ROWS ++ alrt.ROWS;
pub fn find(name: []const u8) ?*const Job { for (&JOBS) |*jb| { if (std.mem.eql(u8, jb.name, name)) return jb; } return null; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
