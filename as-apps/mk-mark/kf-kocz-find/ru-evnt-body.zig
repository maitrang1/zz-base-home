// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build one hand-off event: stable id and JSON body
// Flo: id = kind:plat:hand:brief > body = id, kind, creator facts, scores, time > JSON text
// I/O: kind + Cand + brief name + Sres + now ms (caller) > Evnt (id and body, caller allocator)
// ===================================================================
const std = @import("std"); const type3 = @import("st-find-type.zig");
pub const KSHO = "kocz.shor"; pub const KDRP = "kocz.drop";
pub const Evnt = struct { idkz: []const u8, body: []const u8 };
const Body = struct { idkz: []const u8, kind: []const u8, plat: []const u8, hand: []const u8, name: []const u8, foll: i64, tier: []const u8, brie: []const u8, tota: i64, nich: i64, regi: i64, enga: i64, link: []const u8, timz: i64 };
pub fn evntMake(allo: std.mem.Allocator, kind: []const u8, cnd: type3.Cand, brie: []const u8, res: type3.Sres, nowz: i64) !Evnt { const idkz = try std.fmt.allocPrint(allo, "{s}:{s}:{s}:{s}", .{ kind, cnd.plat, cnd.hand, brie }); const body: Body = .{ .idkz = idkz, .kind = kind, .plat = cnd.plat, .hand = cnd.hand, .name = cnd.name, .foll = cnd.foll, .tier = res.tier, .brie = brie, .tota = res.tota, .nich = res.nich, .regi = res.regi, .enga = res.enga, .link = cnd.link, .timz = nowz }; return .{ .idkz = idkz, .body = try std.json.Stringify.valueAlloc(allo, body, .{}) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
