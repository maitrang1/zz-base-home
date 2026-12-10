// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Event id and JSON body for product push and product hide (no note)
// Flo: kind + item row > id kind:sku:version + one JSON object
// I/O: Item + kind + time (caller) > Evnt{idkz, body} (arena owned)
// ===================================================================
const std = @import("std"); const type3 = @import("st-prod-type.zig");
pub const Evnt = struct { idkz: []const u8, body: []const u8 };
const Body = struct { idkz: []const u8, kind: []const u8, skuz: []const u8, shop: []const u8, titl: []const u8, pric: i64, stoc: i64, stat: []const u8, vers: i64, timz: i64 };
pub const PUSH = "tkps.prod.push"; pub const HIDE = "tkps.prod.hide";
pub fn evntMake(allo: std.mem.Allocator, kind: []const u8, itm: type3.Item, timz: i64) !Evnt { const idkz = try std.fmt.allocPrint(allo, "{s}:{s}:{d}", .{ kind, itm.skuz, itm.vers }); const body: Body = .{ .idkz = idkz, .kind = kind, .skuz = itm.skuz, .shop = itm.shop, .titl = itm.titl, .pric = itm.pric, .stoc = itm.stoc, .stat = itm.stat, .vers = itm.vers, .timz = timz }; return .{ .idkz = idkz, .body = try std.json.Stringify.valueAlloc(allo, body, .{}) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
