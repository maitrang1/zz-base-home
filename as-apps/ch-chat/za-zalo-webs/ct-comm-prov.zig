// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Live proof per job id (J01-J39), kept per account
// Flo: read za-proof.txt (id level lines) > best level wins, never lowered > write whole file or nothing > matrix shows the merged level
// I/O: state dir + id + level 2-5 (caller) > pairs, merged level; one text file in the state dir (no db, no secrets)
// ===================================================================
const std = @import("std"); const ctxz = @import("ct-ctrl-ctxz.zig"); const file = @import("st-stor-file.zig");
const CF = .{ .name = "za-proof.txt", .maxb = 4096, .lomin = 2, .lomax = 5 };
pub const Pair = struct { id: []const u8, lvl: u8 };
pub fn parse(allo: std.mem.Allocator, body: []const u8) ![]Pair { var out: std.ArrayList(Pair) = .empty; var lines = std.mem.tokenizeAny(u8, body, "\r\n"); while (lines.next()) |lin| { var itr = std.mem.tokenizeScalar(u8, lin, ' '); const idz = itr.next() orelse continue; const lvl = std.fmt.parseInt(u8, itr.next() orelse continue, 10) catch continue; if (lvl < CF.lomin or lvl > CF.lomax) continue; try out.append(allo, .{ .id = idz, .lvl = lvl }); } return out.items; }
pub fn levelFor(pairs: []const Pair, idz: []const u8, base: u8) u8 { var best = base; for (pairs) |pr| { if (std.mem.eql(u8, pr.id, idz) and pr.lvl > best) best = pr.lvl; } return best; }
pub fn levelParse(txt: []const u8) ?u8 { const cut = if (txt.len > 0 and (txt[0] == 'L' or txt[0] == 'l')) txt[1..] else txt; const lvl = std.fmt.parseInt(u8, cut, 10) catch return null; if (lvl < CF.lomin or lvl > CF.lomax) return null; return lvl; }
pub fn loadAt(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8) []const Pair { const path = std.fs.path.join(allo, &.{ dirz, CF.name }) catch return &.{}; const body = file.fileRead(allo, iozz, path, CF.maxb) catch return &.{}; return parse(allo, body) catch &.{}; }
pub fn putAt(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, idz: []const u8, lvl: u8) !u8 { const old = loadAt(allo, iozz, dirz); const best = levelFor(old, idz, lvl); var body: std.ArrayList(u8) = .empty; for (old) |pr| { if (!std.mem.eql(u8, pr.id, idz)) try body.appendSlice(allo, try std.fmt.allocPrint(allo, "{s} {d}\n", .{ pr.id, pr.lvl })); } try body.appendSlice(allo, try std.fmt.allocPrint(allo, "{s} {d}\n", .{ idz, best })); try file.fileAtom(allo, iozz, try std.fs.path.join(allo, &.{ dirz, CF.name }), body.items); return best; }
pub fn load(ctx: *ctxz.Ctx) []const Pair { return loadAt(ctx.allo, ctx.iozz, ctx.stat); }
pub fn put(ctx: *ctxz.Ctx, idz: []const u8, lvl: u8) !u8 { return putAt(ctx.allo, ctx.iozz, ctx.stat, idz, lvl); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
