// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Decide per group: send which items, done, or wait
// Flo: items missing since the floor > resume beats caps > open hours, gap, group cap, partner cap, run limit
// I/O: groups + items + sent log + now (caller) > one Task per group
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const load = @import("ru-post-load.zig"); const sent = @import("st-post-sent.zig");
const CF = .{ .dayz = 86400000, .mins = 60000, .hour = 3600000 };
pub const State = enum { send, done, wait };
pub const Why = enum { none, hours, gap, grou_cap, part_cap, run_limit };
pub const Task = struct { grou: []const u8, state: State, why: Why = .none, items: []const []const u8 = &.{}, vari: usize = 0 };
pub const Opts = struct { now: i64, again: bool = false };
pub fn dayStart(conf: cfgz.Conf, now: i64) i64 { const offs = @as(i64, conf.tzon_mins) * CF.mins; return @divFloor(now + offs, CF.dayz) * CF.dayz - offs; }
pub fn isOpen(conf: cfgz.Conf, now: i64) bool { const hour = @divFloor(now - dayStart(conf, now), CF.hour); return hour >= conf.hour_open and hour < conf.hour_shut; }
// one version of the text per group, shifting each day
pub fn variOf(conf: cfgz.Conf, now: i64, indx: usize, num: usize) usize { if (num == 0) return 0; const days: u64 = @intCast(@max(0, @divFloor(now + @as(i64, conf.tzon_mins) * CF.mins, CF.dayz))); return @intCast((days + indx) % num); }
pub fn plan(allo: std.mem.Allocator, conf: cfgz.Conf, store: ?*sent.Sent, post: []const u8, groups: []const load.Grup, items: []const []const u8, texts: usize, opts: Opts) ![]const Task {
const gapz = @as(i64, conf.post_gapz_mins) * CF.mins; const floor: i64 = if (opts.again) opts.now - gapz else 0; const since = dayStart(conf, opts.now); const open = isOpen(conf, opts.now);
var partn: u32 = if (store) |sto| try sto.partDay(since) else 0; var runn: u32 = 0; var out: std.ArrayList(Task) = .empty;
for (groups, 0..) |grup, indx| { var miss: std.ArrayList([]const u8) = .empty; for (items) |item| { const have = if (store) |sto| try sto.done(post, grup.name, item, floor) else false; if (!have) try miss.append(allo, item); }
var task: Task = .{ .grou = grup.name, .state = .wait, .items = miss.items, .vari = variOf(conf, opts.now, indx, texts) }; const resume_it = miss.items.len < items.len;
if (miss.items.len == 0) { task.state = .done; } else if (!open) { task.why = .hours; } else if (!resume_it and store != null and opts.now - try store.?.last(grup.name) < gapz) { task.why = .gap; } else if (!resume_it and store != null and try store.?.grouDay(grup.name, since) >= conf.grou_cap_dayz) { task.why = .grou_cap; } else if (!resume_it and partn >= conf.post_cap_dayz) { task.why = .part_cap; } else if (runn >= conf.run_grou_maxz) { task.why = .run_limit; } else { task.state = .send; runn += 1; if (!resume_it) partn += 1; }
try out.append(allo, task); }
return out.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
