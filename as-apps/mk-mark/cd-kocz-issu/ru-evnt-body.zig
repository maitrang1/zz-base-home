// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build one outbox event for a status change: stable id, JSON body without any address or phone
// Flo: kind + order > id = kind:ref > body JSON with ids, sku, qty, carrier, tracking, time
// I/O: Ordr + kind + time (caller) > Evnt{idkz, body} (arena owned)
// ===================================================================
const std = @import("std"); const type3 = @import("st-code-type.zig");
pub const Evnt = struct { idkz: []const u8, body: []const u8 };
const Body = struct { idkz: []const u8, kind: []const u8, refz: []const u8, plat: []const u8, hand: []const u8, sku: []const u8, qtyz: i64, stat: []const u8, carr: []const u8, trak: []const u8, timz: i64 };
pub fn kindOf(stat: []const u8) ?[]const u8 { if (std.mem.eql(u8, stat, "ship")) return "kocz.samp.ship"; if (std.mem.eql(u8, stat, "dlvd")) return "kocz.samp.dlvd"; if (std.mem.eql(u8, stat, "canc")) return "kocz.samp.canc"; if (std.mem.eql(u8, stat, "retn")) return "kocz.samp.retn"; if (std.mem.eql(u8, stat, "lost")) return "kocz.samp.lost"; return null; }
pub fn evntMake(allo: std.mem.Allocator, kind: []const u8, ord: type3.Ordr, timz: i64) !Evnt { const idkz = try std.fmt.allocPrint(allo, "{s}:{s}", .{ kind, ord.refz }); const body: Body = .{ .idkz = idkz, .kind = kind, .refz = ord.refz, .plat = ord.plat, .hand = ord.hand, .sku = ord.sku, .qtyz = ord.qtyz, .stat = ord.stat, .carr = ord.carr, .trak = ord.trak, .timz = timz }; return .{ .idkz = idkz, .body = try std.json.Stringify.valueAlloc(allo, body, .{}) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
