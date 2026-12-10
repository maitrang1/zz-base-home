// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Match one pb-prod-bund sold line ("ngừng giao dịch Kia Sorento 2026") to the listing it closes: same seller by score, another seller only on the same plate or VIN
// Flo: listings posted before the line within wind_days > plate/VIN equal = 100 (any seller) > same seller: year clash skipped, model 40 + year 30 + text Jaccard x 30 > best >= sold_scor_minz, tie = the latest listing
// I/O: Nich + sold line keys + Items (caller) > Hit or null; pure
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const kn = @import("ru-keyz-norm.zig"); const ps = @import("ru-pair-scor.zig");
const CF = .{ .modl = 40, .year = 30, .text = 30, .dayz = 86_400_000 };
pub const Evnt = struct { iden: []const u8, sell: []const u8, time: i64, keyz: kn.Keyz };
pub const Hit = struct { indx: usize, scor: u32, whyz: []const u8 };
fn have(text: []const u8) bool { return text.len > 0; }
fn scorOf(nich: cfgz.Nich, evnt: *const Evnt, item: *const ps.Item) ?Hit { const ke = evnt.keyz; const ki = item.keyz; if ((have(ke.plat) and std.mem.eql(u8, ke.plat, ki.plat)) or (have(ke.vinz) and std.mem.eql(u8, ke.vinz, ki.vinz))) return .{ .indx = 0, .scor = 100, .whyz = "plat" }; if (!std.mem.eql(u8, evnt.sell, item.sell)) return null; if (ke.year > 0 and ki.year > 0 and ke.year != ki.year) return null;
var scor: u32 = 0; if (have(ke.modl) and std.mem.eql(u8, ke.bran, ki.bran) and std.mem.eql(u8, ke.modl, ki.modl)) scor += CF.modl; if (ke.year > 0 and ke.year == ki.year) scor += CF.year; scor += CF.text * kn.jaccPcnt(ke.grms, ki.grms) / 100; if (scor < nich.sold_scor_minz) return null; return .{ .indx = 0, .scor = scor, .whyz = "sell" }; }
pub fn soldBest(nich: cfgz.Nich, evnt: *const Evnt, items: []const ps.Item) ?Hit { const from = evnt.time - @as(i64, nich.wind_days) * CF.dayz; var best: ?Hit = null; for (items, 0..) |*item, ix| { if (item.frst > evnt.time or item.frst < from) continue; var hit = scorOf(nich, evnt, item) orelse continue; hit.indx = ix; if (best) |bst| { if (hit.scor > bst.scor or (hit.scor == bst.scor and item.frst > items[bst.indx].frst)) best = hit; } else best = hit; } return best; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
