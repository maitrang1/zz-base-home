// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the stored texts again after the reader rules changed, so old rows never keep old values
// Flo: stored rules version = ours? done > else each live text > fields > update only rows that differ > save the version, all in one transaction
// I/O: our niche DB (caller) > rows changed; extr_ai and the text itself are never touched
// ===================================================================
const std = @import("std"); const clea = @import("st-clea-sqli.zig"); const nk = @import("ru-nich-kind.zig");
const CF = .{ .kver = "rulv", .sel = "SELECT acct, thre_iden, mess_iden, rowi, text_clea FROM text WHERE recl=0 AND rowi <= ?;" };
pub fn redoRun(allo: std.mem.Allocator, out: *clea.Out, kind: nk.Kind, cursor: i64) !u32 { if (std.mem.eql(u8, try out.metGet(allo, CF.kver), nk.RULV)) return 0; try out.begin(); errdefer out.rollback(); out.again = true; defer out.again = false;
var aren = std.heap.ArenaAllocator.init(allo); defer aren.deinit(); var nchg: u32 = 0; var sel = try out.dbzz.prep(CF.sel); defer sel.fini(); try sel.bindInt(1, cursor);
while (try sel.step()) { _ = aren.reset(.retain_capacity); const row: clea.Row = .{ .acct = sel.colText(0), .thre = sel.colText(1), .mess = sel.colText(2), .rowi = sel.colInt(3), .vers = "", .from_iden = "", .from_name = "", .time_sent = 0, .kind = "", .text = "", .chgd = false };
try out.extrUp(row, try nk.fieldsOf(aren.allocator(), kind, sel.colText(4))); if (out.dbzz.changes() > 0) nchg += 1; }
try out.metSet(CF.kver, nk.RULV); try out.commit(); return nchg; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
