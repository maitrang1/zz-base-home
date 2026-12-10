// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read-only views of our DB: one bundle with its members and fields (show), and the short counts (stat)
// Flo: open read-only > bund_fina row > members in time order > fields > or: cursor + counts
// I/O: our DB path + bundle id (caller) > Show / Brief (allocator owned); NoBund when the id is not there
// ===================================================================
const std = @import("std"); const ob = @import("st-bund-sqli.zig");
const SQ = .{ .bund = "SELECT bund_iden, anch_iden, acct, thre_iden, from_iden, from_name, time_frst, time_last, text_join, COALESCE(repo_bund, ''), stat, warn, mess_cntz, medi_cntz, repo_cntz FROM bund_fina WHERE bund_iden=?;", .memb = "SELECT mess_iden, kind, side, whyz, time_sent, recl FROM bund_mess WHERE bund_iden=? ORDER BY time_sent, mess_iden;", .fild = "SELECT fild, COALESCE(valu, ''), mess_iden FROM bund_fild WHERE bund_iden=? AND valu IS NOT NULL ORDER BY fild;",
.cbun = "SELECT COUNT(*) FROM bund;", .cevn = "SELECT COUNT(*) FROM evnt;", .corp = "SELECT COUNT(*) FROM orph;" };
pub const Memb = struct { mess: []const u8, kind: []const u8, side: []const u8, whyz: []const u8, time: i64, recl: bool };
pub const Fild = struct { name: []const u8, valu: []const u8, mess: []const u8 };
pub const Show = struct { bund_iden: []const u8, anch_iden: []const u8, acct: []const u8, thre_iden: []const u8, from_iden: []const u8, from_name: []const u8, time_frst: i64, time_last: i64, text_join: []const u8, repo_bund: []const u8, stat: []const u8, warn: []const u8, mess_cntz: i64, medi_cntz: i64, repo_cntz: i64, memb: []Memb, fild: []Fild };
pub const Brief = struct { curs: i64, bund: i64, evnt: i64, orph: i64 };
fn dupe(allo: std.mem.Allocator, stm: *@import("st-stor-sqli.zig").Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
pub fn showOf(allo: std.mem.Allocator, path: [:0]const u8, iden: []const u8) !Show { var out = ob.Out.openRo(path) catch return error.OutSchema; defer out.close(); var stm = try out.dbzz.prep(SQ.bund); defer stm.fini(); try stm.bindText(1, iden); if (!try stm.step()) return error.NoBund;
var res: Show = .{ .bund_iden = try dupe(allo, &stm, 0), .anch_iden = try dupe(allo, &stm, 1), .acct = try dupe(allo, &stm, 2), .thre_iden = try dupe(allo, &stm, 3), .from_iden = try dupe(allo, &stm, 4), .from_name = try dupe(allo, &stm, 5), .time_frst = stm.colInt(6), .time_last = stm.colInt(7), .text_join = try dupe(allo, &stm, 8), .repo_bund = try dupe(allo, &stm, 9), .stat = try dupe(allo, &stm, 10), .warn = try dupe(allo, &stm, 11), .mess_cntz = stm.colInt(12), .medi_cntz = stm.colInt(13), .repo_cntz = stm.colInt(14), .memb = &.{}, .fild = &.{} };
var mem = try out.dbzz.prep(SQ.memb); defer mem.fini(); try mem.bindText(1, iden); var mlis: std.ArrayList(Memb) = .empty; while (try mem.step()) try mlis.append(allo, .{ .mess = try dupe(allo, &mem, 0), .kind = try dupe(allo, &mem, 1), .side = try dupe(allo, &mem, 2), .whyz = try dupe(allo, &mem, 3), .time = mem.colInt(4), .recl = mem.colInt(5) != 0 }); res.memb = mlis.items;
var fld = try out.dbzz.prep(SQ.fild); defer fld.fini(); try fld.bindText(1, iden); var flis: std.ArrayList(Fild) = .empty; while (try fld.step()) try flis.append(allo, .{ .name = try dupe(allo, &fld, 0), .valu = try dupe(allo, &fld, 1), .mess = try dupe(allo, &fld, 2) }); res.fild = flis.items; return res; }
pub fn briefOf(allo: std.mem.Allocator, path: [:0]const u8) !Brief { var out = ob.Out.openRo(path) catch return error.OutSchema; defer out.close(); const curt = try out.metGet(allo, "rowi"); return .{ .curs = if (curt.len == 0) 0 else std.fmt.parseInt(i64, curt, 10) catch return error.OutSchema, .bund = try out.countOf(SQ.cbun), .evnt = try out.countOf(SQ.cevn), .orph = try out.countOf(SQ.corp) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
