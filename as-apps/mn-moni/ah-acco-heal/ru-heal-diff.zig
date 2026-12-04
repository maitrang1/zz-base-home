// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Turn findings into alert events against the open alerts (pure)
// Flo: per account in scope, per finding: none open > rais; worse > esca; better > down; same and due > remi > open alert of a scoped account with no finding > clea
// I/O: open alerts + findings per account + now ms + remind hours (caller) > events (arena owned)
// ===================================================================
const std = @import("std"); const rule = @import("ru-heal-rule.zig"); const snpz = @import("ru-snap-pars.zig");
const CF = .{ .hour = 3600000 };
pub const Open = struct { plat: []const u8, acco: []const u8, kind: []const u8, sevr: rule.Sevr, mill: i64 };
pub const Evnt = struct { evnt: []const u8, plat: []const u8, acco: []const u8, name: []const u8, kind: []const u8, sevr: rule.Sevr, valu: []const u8 };
pub const Acfi = struct { snap: snpz.Snap, find: []const rule.Find };
fn sameAcco(open: Open, snap: snpz.Snap) bool { return std.mem.eql(u8, open.plat, snap.plat) and std.mem.eql(u8, open.acco, snap.acco); }
fn openFind(opens: []const Open, snap: snpz.Snap, kind: []const u8) ?Open { for (opens) |open| { if (sameAcco(open, snap) and std.mem.eql(u8, open.kind, kind)) return open; } return null; }
fn findHas(find: []const rule.Find, kind: []const u8) bool { for (find) |item| { if (std.mem.eql(u8, item.kind, kind)) return true; } return false; }
pub fn diffMake(allo: std.mem.Allocator, opens: []const Open, acfi: []const Acfi, nowz: i64, remi_hour: u32) ![]const Evnt { var list: std.ArrayList(Evnt) = .empty; for (acfi) |item| { const snap = item.snap; for (item.find) |find| { const evnt: ?[]const u8 = if (openFind(opens, snap, find.kind)) |open| (if (open.sevr != find.sevr) (if (find.sevr == .crit) "esca" else "down") else if (remi_hour > 0 and nowz - open.mill >= @as(i64, remi_hour) * CF.hour) "remi" else null) else "rais"; if (evnt) |name| try list.append(allo, .{ .evnt = name, .plat = snap.plat, .acco = snap.acco, .name = snap.name, .kind = find.kind, .sevr = find.sevr, .valu = find.valu }); }
for (opens) |open| { if (sameAcco(open, snap) and !findHas(item.find, open.kind)) try list.append(allo, .{ .evnt = "clea", .plat = snap.plat, .acco = snap.acco, .name = snap.name, .kind = open.kind, .sevr = open.sevr, .valu = "" }); } } return list.items; } // an open alert of an account out of scope is never touched
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
