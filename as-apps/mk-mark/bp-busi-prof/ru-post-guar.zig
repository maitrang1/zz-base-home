// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Guards that gate every post before any call
// Flo: banned claims > send-hours window > per-day and per-week caps > first failing guard wins
// I/O: Conf + Offe + now ms + cap counts (caller) > Verd (pass, short code, plain reason)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const offz = @import("ru-offe-load.zig"); const datz = @import("ut-date-calc.zig"); const ledg = @import("st-ledg-file.zig");
pub const Verd = struct { pass: bool, code: []const u8 = "", why: []const u8 = "" };
fn hitIn(conf: cfgz.Conf, text: []const u8) ?[]const u8 { for (conf.bans_list) |bann| { if (std.ascii.findIgnoreCase(text, bann) != null) return bann; } return null; }
pub fn bansHit(conf: cfgz.Conf, offe: offz.Offe) ?[]const u8 { if (hitIn(conf, offe.text)) |hit| return hit; if (hitIn(conf, offe.titl)) |hit| return hit; if (hitIn(conf, offe.term)) |hit| return hit; return hitIn(conf, offe.code); }
pub fn hoursOpen(conf: cfgz.Conf, mill: i64) bool { const loca = datz.locaOf(mill, conf.zone_offs_mins); return loca.hour >= conf.wind_star_hour and loca.hour < conf.wind_endz_hour; }
pub fn check(conf: cfgz.Conf, offe: offz.Offe, mill: i64, caps: ledg.Caps) Verd { if (bansHit(conf, offe) != null) return .{ .pass = false, .code = "bans", .why = "text has a banned claim (see bans_list)" }; if (!hoursOpen(conf, mill)) return .{ .pass = false, .code = "hour", .why = "outside the send window (wind_star_hour to wind_endz_hour, local)" }; if (caps.dayz >= conf.posz_dayz_maxz) return .{ .pass = false, .code = "capd", .why = "day cap reached for this location (posz_dayz_maxz)" }; if (caps.wekz >= conf.posz_wekz_maxz) return .{ .pass = false, .code = "capw", .why = "week cap reached for this location (posz_wekz_maxz)" }; return .{ .pass = true }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
