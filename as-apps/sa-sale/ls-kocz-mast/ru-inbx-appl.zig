// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Apply one upstream outbox event (kf-kocz-find, sd-kocz-ship, cd-kocz-issu) to the master
// Flo: parse JSON line > unknown kind = skip > seen id = same > find or add the creator > counters > forward-only status bump > remember the id
// I/O: Dbzz + Conf + one ndj line (caller) > Iapp; the caller owns the transaction
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const sqli = @import("st-mast-sqli.zig"); const ksto = @import("st-mast-kocz.zig"); const rsto = @import("st-mast-rslt.zig"); const ssto = @import("st-mast-seen.zig"); const oper = @import("ru-kocz-oper.zig"); const vali = @import("ru-kocz-vali.zig"); const type3 = @import("st-mast-type.zig");
pub const Iapp = enum { applied, same, skipped };
pub const Kind = enum { shor, drop, ship, dlvd, canc, retn, lost, issu, retr };
const MAP = [_]struct { name: []const u8, kind: Kind }{ .{ .name = "kocz.shor", .kind = .shor }, .{ .name = "kocz.drop", .kind = .drop }, .{ .name = "kocz.samp.ship", .kind = .ship }, .{ .name = "kocz.samp.dlvd", .kind = .dlvd }, .{ .name = "kocz.samp.canc", .kind = .canc }, .{ .name = "kocz.samp.retn", .kind = .retn }, .{ .name = "kocz.samp.lost", .kind = .lost }, .{ .name = "kocz.code.issu", .kind = .issu }, .{ .name = "kocz.code.retr", .kind = .retr } };
pub const Ival = struct { idkz: []const u8, name: []const u8, kind: Kind, plat: []const u8, hand: []const u8, timz: i64, nick: []const u8 = "", tier: []const u8 = "", foll: i64 = -1, link: []const u8 = "", brie: []const u8 = "", tota: i64 = -1, codz: []const u8 = "" };
pub fn kindOf(name: []const u8) ?Kind { for (MAP) |item| { if (std.mem.eql(u8, item.name, name)) return item.kind; } return null; }
fn strOf(obj: std.json.ObjectMap, key: []const u8, need: bool) ![]const u8 { const valu = obj.get(key) orelse return if (need) error.BadEvnt else ""; return switch (valu) { .string => |text| text, .null => if (need) error.BadEvnt else "", else => error.BadEvnt }; }
fn intOf(obj: std.json.ObjectMap, key: []const u8, need: bool) !i64 { const valu = obj.get(key) orelse return if (need) error.BadEvnt else -1; return switch (valu) { .integer => |numb| numb, .null => if (need) error.BadEvnt else -1, else => error.BadEvnt }; }
pub fn lineRead(allo: std.mem.Allocator, conf: cfgz.Conf, line: []const u8) !?Ival { const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, std.mem.trimEnd(u8, line, "\r"), .{}) catch return error.BadEvnt; if (valu != .object) return error.BadEvnt; const obj = valu.object; const name = try strOf(obj, "kind", true); const kind = kindOf(name) orelse return null; const idkz = try strOf(obj, "idkz", true); if (idkz.len == 0 or idkz.len > 300) return error.BadEvnt; const timz = try intOf(obj, "timz", true); if (timz <= 0) return error.BadEvnt;
var ival: Ival = .{ .idkz = idkz, .name = name, .kind = kind, .plat = try vali.platCano(conf, try strOf(obj, "plat", true)), .hand = try vali.handCano(allo, try strOf(obj, "hand", true)), .timz = timz };
ival.nick = vali.textCano(allo, try strOf(obj, "name", false), 200) catch ""; ival.tier = vali.tierCano(conf, try strOf(obj, "tier", false)) catch ""; ival.foll = @max(try intOf(obj, "foll", false), -1); ival.link = vali.linkCano(try strOf(obj, "link", false)) catch ""; ival.brie = vali.textCano(allo, try strOf(obj, "brie", false), 64) catch ""; ival.tota = try intOf(obj, "tota", false); ival.codz = vali.textCano(allo, try strOf(obj, "codz", false), 64) catch ""; return ival; }
fn fillEmpty(dbzz: *sqli.Dbzz, koc: type3.Kocz, ival: Ival, nowz: i64) !void { var merg = koc; if (merg.name.len == 0) merg.name = ival.nick; if (merg.tier.len == 0) merg.tier = ival.tier; if (merg.foll == 0 and ival.foll > 0) merg.foll = ival.foll; if (merg.link.len == 0) merg.link = ival.link; if (std.mem.eql(u8, merg.name, koc.name) and std.mem.eql(u8, merg.tier, koc.tier) and merg.foll == koc.foll and std.mem.eql(u8, merg.link, koc.link)) return; try ksto.setFill(dbzz, koc.keyz, merg, nowz); }
pub fn applyOne(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, ival: Ival, nowz: i64) !Iapp { if (try ssto.have(dbzz, ival.idkz)) return .same; const found = try ksto.getPlha(dbzz, allo, ival.plat, ival.hand);
if (found == null and ival.kind == .drop) { try ssto.add(dbzz, ival.idkz, ival.name, nowz); return .same; }
const koc = found orelse try oper.newOne(allo, dbzz, .{ .plat = ival.plat, .hand = ival.hand, .name = ival.nick, .tier = ival.tier, .foll = ival.foll, .link = ival.link }, ival.name, nowz);
if (std.mem.eql(u8, koc.stat, "bloc")) { try ssto.add(dbzz, ival.idkz, ival.name, nowz); return .same; }
switch (ival.kind) { .shor => { if (found != null) try fillEmpty(dbzz, koc, ival, nowz); try rsto.incr(dbzz, koc.keyz, .shor, ival.timz); if (ival.tota >= 0) try rsto.scorSet(dbzz, koc.keyz, ival.tota, ival.brie); _ = try oper.bumpOne(allo, dbzz, koc, "shor", ival.name, nowz); },
.drop => { if (std.mem.eql(u8, koc.stat, "pros") or std.mem.eql(u8, koc.stat, "shor")) _ = try oper.statSet(allo, dbzz, koc, "drop", ival.name, "", nowz); },
.ship => { try rsto.incr(dbzz, koc.keyz, .ship, ival.timz); _ = try oper.bumpOne(allo, dbzz, koc, "cont", ival.name, nowz); }, .dlvd => { try rsto.incr(dbzz, koc.keyz, .dlvd, ival.timz); _ = try oper.bumpOne(allo, dbzz, koc, "cont", ival.name, nowz); },
.canc, .retn, .lost => try rsto.incr(dbzz, koc.keyz, .fail, ival.timz),
.issu => { try rsto.incr(dbzz, koc.keyz, .issu, ival.timz); if (ival.codz.len > 0) try rsto.codzSet(dbzz, koc.keyz, ival.codz); _ = try oper.bumpOne(allo, dbzz, koc, "actv", ival.name, nowz); },
.retr => { try rsto.incr(dbzz, koc.keyz, .retr, ival.timz); if (ival.codz.len > 0) try rsto.codzDrop(dbzz, koc.keyz, ival.codz); } }
try ssto.add(dbzz, ival.idkz, ival.name, nowz); return .applied; }
pub fn applyLine(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, conf: cfgz.Conf, line: []const u8, nowz: i64) !Iapp { const ival = (try lineRead(allo, conf, line)) orelse return .skipped; return applyOne(allo, dbzz, ival, nowz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
