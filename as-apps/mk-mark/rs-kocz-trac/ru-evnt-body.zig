// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Event id and JSON body for a saved result row (no note)
// Flo: metrics row + counter > unique id + one JSON object
// I/O: Metr + plat + hand + nth + time (caller) > Evnt{idkz, body} (arena owned)
// ===================================================================
const std = @import("std"); const type3 = @import("st-trac-type.zig"); const calc = @import("ru-trac-calc.zig");
pub const Evnt = struct { idkz: []const u8, body: []const u8 };
pub const UPDA = "kocz.rslt.upda";
const Mbod = struct { idkz: []const u8, kind: []const u8, plat: []const u8, hand: []const u8, camp: []const u8, day: []const u8, view: i64, lead: i64, ordr: i64, cost: i64, timz: i64 };
pub fn prefMake(allo: std.mem.Allocator, met: type3.Metr) ![]const u8 { return std.fmt.allocPrint(allo, "{s}:{d}:", .{ UPDA, met.keyz }); }
pub fn evntMake(allo: std.mem.Allocator, met: type3.Metr, nthz: i64, timz: i64) !Evnt { const idkz = try std.fmt.allocPrint(allo, "{s}{d}", .{ try prefMake(allo, met), nthz }); var dbuf: [16]u8 = undefined; const dayt = try allo.dupe(u8, try calc.dayText(&dbuf, met.dayz)); const body: Mbod = .{ .idkz = idkz, .kind = UPDA, .plat = met.plat, .hand = met.hand, .camp = met.camp, .day = dayt, .view = met.view, .lead = met.lead, .ordr = met.ordr, .cost = met.cost, .timz = timz }; return .{ .idkz = idkz, .body = try std.json.Stringify.valueAlloc(allo, body, .{}) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
