// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The text app read its fields again: refresh the fields of final bundles; members, text and warnings stay
// Flo: source rules version = the one we saw? done > else each bundle: fields of its caption members > differ from ours > rewrite > remember the version
// I/O: Work + source version (inside the caller transaction) > bund_fild rows; returns bundles changed
// ===================================================================
const std = @import("std"); const wr = @import("ru-bund-writ.zig"); const ed = @import("ru-bund-edit.zig"); const ob = @import("st-bund-sqli.zig");
const CF = .{ .kver = "rulv", .bnds = "SELECT bund_iden, acct, thre_iden, from_iden FROM bund WHERE stat <> 'recl' ORDER BY bund_iden;", .have = "SELECT fild, valu FROM bund_fild WHERE bund_iden=? AND valu IS NOT NULL;" };
const Bnd = struct { iden: []const u8, key: ob.Key };
fn same(wk: *wr.Work, bund: []const u8, flds: []const ed.Fv) !bool { var stm = try wk.out.dbzz.prep(CF.have); defer stm.fini(); try stm.bindText(1, bund); var num: usize = 0; while (try stm.step()) { num += 1; for (flds) |fff| { if (std.mem.eql(u8, fff.name, stm.colText(0)) and std.mem.eql(u8, fff.valu, stm.colText(1))) break; } else return false; } return num == flds.len; }
fn one(wk: *wr.Work, bnd: Bnd) !bool { var flds: std.ArrayList(ed.Fv) = .empty; for (try wk.out.membList(wk.allo, bnd.iden)) |mem| { if (!std.mem.eql(u8, mem.kind, "capt")) continue; const got = try wk.srcz.textOne(wk.allo, bnd.key.acct, bnd.key.thre, mem.mess) orelse return false; if (got.recl) continue; _ = try ed.fildAdd(wk.allo, &flds, got.fild, mem.mess); }
if (try same(wk, bnd.iden, flds.items)) return false; try wk.out.fildNull(bnd.iden); for (flds.items) |fff| try wk.out.fildPut(bnd.iden, fff.name, fff.valu, fff.mess); return true; }
pub fn redoRun(wk: *wr.Work, srcv: []const u8) !u32 { if (srcv.len == 0 or std.mem.eql(u8, try wk.out.metGet(wk.allo, CF.kver), srcv)) return 0; var list: std.ArrayList(Bnd) = .empty; { var stm = try wk.out.dbzz.prep(CF.bnds); defer stm.fini(); while (try stm.step()) try list.append(wk.allo, .{ .iden = try wk.allo.dupe(u8, stm.colText(0)), .key = .{ .acct = try wk.allo.dupe(u8, stm.colText(1)), .thre = try wk.allo.dupe(u8, stm.colText(2)), .from = try wk.allo.dupe(u8, stm.colText(3)) } }); }
var nchg: u32 = 0; for (list.items) |bnd| { if (try one(wk, bnd)) nchg += 1; } try wk.out.metSet(CF.kver, srcv); return nchg; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
