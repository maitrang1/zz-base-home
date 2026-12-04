// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Fresh check: days since the newest photo
// Flo: photo days in > newest day > age vs fres_dayz_maxz > cover seen > stale when none or too old
// I/O: Conf + photo days and categories + today + queue left (caller) > Fres row (plain values)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const datz = @import("ut-date-calc.zig");
pub const Seen = struct { dayn: i64, cate: []const u8 };
pub const Fres = struct { loca: []const u8, sour: []const u8, photos: usize, newest: []const u8, age_days: ?i64, cover: bool, queue: usize, stale: bool, more: bool = false };
pub fn rfcDay(text: []const u8) ?i64 { if (text.len < 10) return null; const dayz = datz.parse(text[0..10]) catch return null; return datz.dayNum(dayz); }
pub fn judge(allo: std.mem.Allocator, conf: cfgz.Conf, loca: []const u8, sour: []const u8, seen: []const Seen, today: i64, queue: usize) !Fres { var newn: ?i64 = null; var covr = false; for (seen) |each| { if (newn == null or each.dayn > newn.?) newn = each.dayn; if (std.mem.eql(u8, each.cate, "COVER")) covr = true; } var outp: Fres = .{ .loca = loca, .sour = sour, .photos = seen.len, .newest = "", .age_days = null, .cover = covr, .queue = queue, .stale = true }; const newd = newn orelse return outp; var dbuf: [10]u8 = undefined; outp.newest = try allo.dupe(u8, datz.fmtz(&dbuf, datz.dayOfNum(newd))); const agez = @max(today - newd, 0); outp.age_days = agez; outp.stale = agez > conf.fres_dayz_maxz; return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
