// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The calendar: next free post time for one channel: not before now or the last slot + gap, inside the local hours [hour_from, hour_toto), at most day_maxz per local day; is a slot still live / free
// Flo: start = max(now, last + gap) > into local time (utcz_mins) > before the window = window start; at or after its end = next day's start > day full = next day > back to UTC ms
// I/O: now + taken slots (UTC ms) + channel + offset (caller) > UTC ms of the next slot; pure, no clock
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .mins = 60_000, .hour = 3_600_000, .dayz = 86_400_000, .tryz = 400 };
fn dayOf(locl: i64) i64 { return @divFloor(locl, CF.dayz); }
fn cntDay(taken: []const i64, offs: i64, dayn: i64) u32 { var cntz: u32 = 0; for (taken) |one| { if (dayOf(one + offs) == dayn) cntz += 1; } return cntz; }
fn gapOf(chan: cfgz.Chan) i64 { return @as(i64, chan.gap_mins) * CF.mins; }
// a slot is live until it is one gap late
pub fn slotLive(slot: i64, nowz: i64, chan: cfgz.Chan) bool { return slot > 0 and slot + gapOf(chan) >= nowz; }
// still free for one item: no taken slot inside the gap, and room on its local day
pub fn slotFree(slot: i64, taken: []const i64, chan: cfgz.Chan, utcz_mins: i32) bool { const offs: i64 = @as(i64, utcz_mins) * CF.mins; for (taken) |one| { if (one == slot or @abs(one - slot) < gapOf(chan)) return false; } return cntDay(taken, offs, dayOf(slot + offs)) < chan.day_maxz; }
pub fn slotNext(nowz: i64, taken: []const i64, chan: cfgz.Chan, utcz_mins: i32) i64 { const offs: i64 = @as(i64, utcz_mins) * CF.mins; var last: i64 = std.math.minInt(i64); for (taken) |one| last = @max(last, one); const gapz: i64 = @as(i64, chan.gap_mins) * CF.mins; var locl = @max(nowz, if (last == std.math.minInt(i64)) nowz else last + gapz) + offs; const from: i64 = @as(i64, chan.hour_from) * CF.hour; const toto: i64 = @as(i64, chan.hour_toto) * CF.hour;
var tryz: u32 = 0; while (tryz < CF.tryz) : (tryz += 1) { const dayn = dayOf(locl); const inday = locl - dayn * CF.dayz; if (inday < from) { locl = dayn * CF.dayz + from; continue; } if (inday >= toto) { locl = (dayn + 1) * CF.dayz + from; continue; } if (cntDay(taken, offs, dayn) >= chan.day_maxz) { locl = (dayn + 1) * CF.dayz + from; continue; } break; } return locl - offs; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
