// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Event id and JSON body for a confirmed referral-to-order match (no personal data beyond the ids already on the order)
// Flo: order row + code row > id = kind:ordz > one JSON object
// I/O: Ordr + Code + time (caller) > Evnt{idkz, body} (arena owned)
// ===================================================================
const std = @import("std"); const type3 = @import("st-trac-type.zig");
pub const Evnt = struct { idkz: []const u8, body: []const u8 };
const Body = struct { idkz: []const u8, kind: []const u8, ordz: []const u8, codz: []const u8, plat: []const u8, hand: []const u8, camp: []const u8, cust: []const u8, amnt: i64, rfer: i64, refe: i64, timz: i64 };
pub const CONF = "trac.matc.conf";
pub fn evntMake(allo: std.mem.Allocator, ord: type3.Ordr, cod: type3.Code, timz: i64) !Evnt { const idkz = try std.fmt.allocPrint(allo, "{s}:{s}", .{ CONF, ord.ordz }); const body: Body = .{ .idkz = idkz, .kind = CONF, .ordz = ord.ordz, .codz = cod.codz, .plat = cod.plat, .hand = cod.hand, .camp = cod.camp, .cust = ord.cust, .amnt = ord.amnt, .rfer = cod.rfer, .refe = cod.refe, .timz = timz }; return .{ .idkz = idkz, .body = try std.json.Stringify.valueAlloc(allo, body, .{}) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
