// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Health rules for one account snapshot (pure): what is wrong and how bad
// Flo: stale data > status (kind acco_<status>) > closed stops here > payment > spend cap > prepaid runway > card expiry > disapproved and limited ads > admins > owner > verification
// I/O: Conf + Snap + now ms (caller) > findings in a fixed order (arena owned); a missing field skips its rule
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const snpz = @import("ru-snap-pars.zig");
const CF = .{ .hour = 3600000, .dayz = 86400 };
pub const Sevr = enum { warn, crit };
pub const Find = struct { kind: []const u8, sevr: Sevr, valu: []const u8 };
pub const KIND = [_][]const u8{ "snap_old", "acco_",  "paym_fail", "spen_capz", "fund_lowz", "card_expi", "ads_disa", "ads_limi", "admi_lowz", "owne_pers", "veri_miss" };
pub fn dayzCivi(year: i64, mont: i64, dayz: i64) i64 { const yerz = if (mont <= 2) year - 1 else year; const eraz = @divFloor(yerz, 400); const yoez = yerz - eraz * 400; const mpzz = @mod(mont + 9, 12); const doyz = @divFloor(153 * mpzz + 2, 5) + dayz - 1; const doez = yoez * 365 + @divFloor(yoez, 4) - @divFloor(yoez, 100) + doyz; return eraz * 146097 + doez - 719468; } // days since 1970-01-01 (proleptic Gregorian)
pub fn dayzToda(nowz: i64, tzzz_minu: i32) i64 { return @divFloor(@divFloor(nowz, 1000) + @as(i64, tzzz_minu) * 60, CF.dayz); }
pub fn cardLeft(card: []const u8, toda: i64) i64 { const year = std.fmt.parseInt(u16, card[0..4], 10) catch return 0; const mont = std.fmt.parseInt(u8, card[5..7], 10) catch return 0; const last = std.time.epoch.getDaysInMonth(year, @enumFromInt(mont)); return dayzCivi(year, mont, last) - toda; } // a card is good through the last day of its month
fn sevrStat(stat: []const u8) Sevr { return if (std.mem.eql(u8, stat, "disabled") or std.mem.eql(u8, stat, "unsettled")) .crit else .warn; }
fn addz(allo: std.mem.Allocator, list: *std.ArrayList(Find), kind: []const u8, sevr: Sevr, comptime fmtz: []const u8, args: anytype) !void { try list.append(allo, .{ .kind = kind, .sevr = sevr, .valu = try std.fmt.allocPrint(allo, fmtz, args) }); }
pub fn healFind(allo: std.mem.Allocator, conf: cfgz.Conf, snap: snpz.Snap, nowz: i64) ![]const Find { var list: std.ArrayList(Find) = .empty; const ageh = nowz - snap.ts_ms; if (conf.snap_maxz_hour > 0 and ageh > @as(i64, conf.snap_maxz_hour) * CF.hour) try addz(allo, &list, "snap_old", .crit, "{d}h old", .{@divFloor(ageh, CF.hour)});
if (!std.mem.eql(u8, snap.stat, "active")) try addz(allo, &list, try std.fmt.allocPrint(allo, "acco_{s}", .{snap.stat}), sevrStat(snap.stat), "{s}", .{snap.stat}); if (std.mem.eql(u8, snap.stat, "closed")) return list.items; // closed on purpose: one warning, nothing else; one kind per status, so review to grace clears one alert and raises the other
if (snap.paym_fail) try addz(allo, &list, "paym_fail", .crit, "payment failed", .{});
if (snap.spen_capz) |capz| { if (capz > 0) { if (snap.spen_amou) |amou| { const pcnt: u128 = @as(u128, amou) * 100 / capz; if (amou >= capz) { try addz(allo, &list, "spen_capz", .crit, "{d}% of the cap", .{pcnt}); } else if (conf.capz_warn_pcnt > 0 and pcnt >= conf.capz_warn_pcnt) try addz(allo, &list, "spen_capz", .warn, "{d}% of the cap", .{pcnt}); } } } // cap 0 = no cap (Meta)
if (snap.fund_left) |left| { if (left == 0) { try addz(allo, &list, "fund_lowz", .crit, "0 left", .{}); } else if (snap.dail_spen) |dail| { if (dail > 0) { const tent: u128 = @as(u128, left) * 10 / dail; const crit = conf.fund_crit_dayz > 0 and @as(u128, left) < @as(u128, dail) * conf.fund_crit_dayz; const warn = conf.fund_warn_dayz > 0 and @as(u128, left) < @as(u128, dail) * conf.fund_warn_dayz; if (crit or warn) try addz(allo, &list, "fund_lowz", if (crit) .crit else .warn, "{d}.{d} days left", .{ tent / 10, tent % 10 }); } } }
if (snap.card_expi.len > 0) { const left = cardLeft(snap.card_expi, dayzToda(nowz, conf.tzzz_minu)); if (left < 0) { try addz(allo, &list, "card_expi", .crit, "expired {s}", .{snap.card_expi}); } else if (conf.card_warn_dayz > 0 and left <= conf.card_warn_dayz) try addz(allo, &list, "card_expi", .warn, "expires in {d} days", .{left}); }
if (snap.ads_disa) |coun| { if (coun > 0) try addz(allo, &list, "ads_disa", if (conf.disa_crit_coun > 0 and coun >= conf.disa_crit_coun) .crit else .warn, "{d} ads", .{coun}); } if (snap.ads_limi) |coun| { if (coun > 0) try addz(allo, &list, "ads_limi", .warn, "{d} ads", .{coun}); }
if (snap.admi_coun) |coun| { if (conf.admi_minz > 0 and coun < conf.admi_minz) try addz(allo, &list, "admi_lowz", .warn, "admins {d} (want {d})", .{ coun, conf.admi_minz }); } if (snap.owne_busi) |busi| { if (!busi) try addz(allo, &list, "owne_pers", .warn, "owned by a person, not the business", .{}); } if (snap.veri_okay) |okay| { if (!okay) try addz(allo, &list, "veri_miss", .warn, "business not verified", .{}); }
return list.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
