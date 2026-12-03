// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Business-hours clock: milliseconds of open time between two moments, alert level
// Flo: shift UTC ms by the time zone > walk local days > add the overlap with each open day's window > compare with the target
// I/O: two UTC ms + Conf (caller) > open-time ms, level 0-3
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
pub const DAYZ: i64 = 86400000; pub const MINZ: i64 = 60000;
pub fn weekDay(dayz: i64) u8 { return @intCast(@mod(dayz + 3, 7) + 1); }
fn dayOpen(conf: cfgz.Conf, dayz: i64) bool { const want: u8 = '0' + weekDay(dayz); return std.mem.indexOfScalar(u8, conf.days_open, want) != null; }
fn allTime(conf: cfgz.Conf) bool { return conf.open_mins == 0 and conf.clos_mins == 1440 and conf.days_open.len == 7; }
pub fn busiMill(conf: cfgz.Conf, from: i64, upto: i64) i64 { if (upto <= from) return 0; if (allTime(conf)) return upto - from; const offz: i64 = @as(i64, conf.tzon_mins) * MINZ; const spnz: i64 = @as(i64, conf.span_days_maxz) * DAYZ; const lafr = @max(from, upto - spnz) + offz; const laup = upto + offz; var dayz = @divFloor(lafr, DAYZ); const last = @divFloor(laup, DAYZ); var sumz: i64 = 0; while (dayz <= last) : (dayz += 1) { if (!dayOpen(conf, dayz)) continue; const opnz = dayz * DAYZ + @as(i64, conf.open_mins) * MINZ; const clsz = dayz * DAYZ + @as(i64, conf.clos_mins) * MINZ; const lowz = @max(opnz, lafr); const higz = @min(clsz, laup); if (higz > lowz) sumz += higz - lowz; } return sumz; }
pub const Chan = enum { msgr, zalo, site, mail };
pub fn targMill(conf: cfgz.Conf, chan: Chan) i64 { const mins: u32 = switch (chan) { .msgr => conf.msgr_targ_mins, .zalo => conf.zalo_targ_mins, .site => conf.site_targ_mins, .mail => conf.mail_targ_mins }; return @as(i64, mins) * MINZ; }
pub fn levlOf(conf: cfgz.Conf, elap: i64, targ: i64) u8 { if (elap * 100 >= targ * @as(i64, conf.esca_pcnt)) return 3; if (elap >= targ) return 2; if (elap * 100 >= targ * @as(i64, conf.warn_pcnt)) return 1; return 0; }
pub fn levlName(levl: i64) []const u8 { return switch (levl) { 1 => "warn", 2 => "breach", 3 => "escalate", else => "ok" }; }
pub const Judg = struct { elap: i64, targ: i64, levl: u8 };
pub fn judge(conf: cfgz.Conf, chan: []const u8, wait: i64, nowz: i64) !Judg { const chnz = std.meta.stringToEnum(Chan, chan) orelse return error.BadChan; const targ = targMill(conf, chnz); const elap = busiMill(conf, wait, nowz); return .{ .elap = elap, .targ = targ, .levl = levlOf(conf, elap, targ) }; }
pub fn loclText(allo: std.mem.Allocator, conf: cfgz.Conf, mill: i64) ![]u8 { const secz: u64 = @intCast(@max(0, @divFloor(mill + @as(i64, conf.tzon_mins) * MINZ, 1000))); const epoc: std.time.epoch.EpochSeconds = .{ .secs = secz }; const yday = epoc.getEpochDay().calculateYearDay(); const mday = yday.calculateMonthDay(); const dsec = epoc.getDaySeconds(); return std.fmt.allocPrint(allo, "{d:0>4}-{d:0>2}-{d:0>2} {d:0>2}:{d:0>2}", .{ yday.year, mday.month.numeric(), mday.day_index + 1, dsec.getHoursIntoDay(), dsec.getMinutesIntoHour() }); }
pub fn minsText(allo: std.mem.Allocator, mill: i64) ![]u8 { const tent = @divTrunc(@max(0, mill), 6000); return std.fmt.allocPrint(allo, "{d}.{d}", .{ @divTrunc(tent, 10), @mod(tent, 10) }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
