// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: When an alert may go out: after the debounce, and never inside the local quiet hours (moved to their end)
// Flo: made + debounce > local minute of day > inside [from, to) (wraps midnight when from > to)? > end of the window
// I/O: times in ms UTC + minutes > due time in ms UTC
// ===================================================================
const std = @import("std");
const CF = .{ .mins = 60_000, .dayz = 1440 };
pub fn inQuiet(mill: i64, utcz_mins: i32, from: u32, toto: u32) bool { if (from == toto) return false; const mday = @mod(@divFloor(mill, CF.mins) + utcz_mins, CF.dayz); const fmin: i64 = from * 60; const tmin: i64 = toto * 60; return if (from < toto) (mday >= fmin and mday < tmin) else (mday >= fmin or mday < tmin); }
// made + dbnc_mins, then pushed to the end of the quiet hours when it falls inside them
pub fn dueOf(made: i64, dbnc_mins: u32, utcz_mins: i32, from: u32, toto: u32) i64 { const base = made + @as(i64, dbnc_mins) * CF.mins; if (!inQuiet(base, utcz_mins, from, toto)) return base; const mins = @divFloor(base, CF.mins); const mday = @mod(mins + utcz_mins, CF.dayz); const tmin: i64 = toto * 60; const wait = if (mday < tmin) tmin - mday else CF.dayz - mday + tmin; return (mins + wait) * CF.mins; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
