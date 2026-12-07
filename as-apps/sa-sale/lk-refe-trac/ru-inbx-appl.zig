// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Apply one upstream gv-refe-code outbox event (refe.code.issu, refe.code.retr) to the code mirror
// Flo: parse JSON line > unknown kind = skip > seen id = same > upsert the code mirror row (forward-only by updt) > remember the id
// I/O: Dbzz + one ndj line (caller) > Iapp; the caller owns the transaction
// ===================================================================
const std = @import("std"); const sqli = @import("st-trac-sqli.zig"); const csto = @import("st-trac-code.zig"); const ssto = @import("st-trac-seen.zig"); const type3 = @import("st-trac-type.zig");
pub const Iapp = enum { applied, same, skipped };
pub const Kind = enum { issu, retr };
const MAP = [_]struct { name: []const u8, kind: Kind }{ .{ .name = "refe.code.issu", .kind = .issu }, .{ .name = "refe.code.retr", .kind = .retr } };
pub const Ival = struct { idkz: []const u8, name: []const u8, kind: Kind, codz: []const u8, plat: []const u8, hand: []const u8, camp: []const u8, rfer: i64, refe: i64, stat: []const u8, timz: i64 };
pub fn kindOf(name: []const u8) ?Kind { for (MAP) |item| { if (std.mem.eql(u8, item.name, name)) return item.kind; } return null; }
fn strOf(obj: std.json.ObjectMap, key: []const u8, need: bool) ![]const u8 { const valu = obj.get(key) orelse return if (need) error.BadEvnt else ""; return switch (valu) { .string => |text| text, .null => if (need) error.BadEvnt else "", else => error.BadEvnt }; }
fn intOf(obj: std.json.ObjectMap, key: []const u8, need: bool) !i64 { const valu = obj.get(key) orelse return if (need) error.BadEvnt else 0; return switch (valu) { .integer => |numb| numb, .null => if (need) error.BadEvnt else 0, else => error.BadEvnt }; }
pub fn lineRead(allo: std.mem.Allocator, line: []const u8) !?Ival { const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, std.mem.trimEnd(u8, line, "\r"), .{}) catch return error.BadEvnt; if (valu != .object) return error.BadEvnt; const obj = valu.object; const name = try strOf(obj, "kind", true); const kind = kindOf(name) orelse return null; const idkz = try strOf(obj, "idkz", true); if (idkz.len == 0 or idkz.len > 300) return error.BadEvnt; const timz = try intOf(obj, "timz", true); if (timz <= 0) return error.BadEvnt;
return .{ .idkz = idkz, .name = name, .kind = kind, .codz = try strOf(obj, "codz", true), .plat = try strOf(obj, "plat", true), .hand = try strOf(obj, "hand", true), .camp = try strOf(obj, "camp", true), .rfer = try intOf(obj, "rfer", false), .refe = try intOf(obj, "refe", false), .stat = try strOf(obj, "stat", true), .timz = timz }; }
pub fn applyOne(dbzz: *sqli.Dbzz, ival: Ival, nowz: i64) !Iapp { if (try ssto.have(dbzz, ival.idkz)) return .same; const cod: type3.Code = .{ .codz = ival.codz, .plat = ival.plat, .hand = ival.hand, .camp = ival.camp, .rfer = ival.rfer, .refe = ival.refe, .stat = ival.stat, .updt = ival.timz, .rett = if (ival.kind == .retr) ival.timz else 0 }; try csto.upsert(dbzz, cod); try ssto.add(dbzz, ival.idkz, ival.name, nowz); return .applied; }
pub fn applyLine(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, line: []const u8, nowz: i64) !Iapp { const ival = (try lineRead(allo, line)) orelse return .skipped; return applyOne(dbzz, ival, nowz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
