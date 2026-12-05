// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Name upkeep for the message store: thread names refresh, 1:1 fill from the other side's sender name
// Flo: every cycle set thread names that changed (never blank) > fill a blank 1:1 thread name from the newest named message of that person
// I/O: Stor + Conv list (caller) > thre rows updated; a blank never replaces a known name
// ===================================================================
const std = @import("std"); const st = @import("st-mess-data.zig"); const brid = @import("ru-page-brid.zig");
const FILL = "UPDATE thre SET name=(SELECT m.from_name FROM mess m WHERE m.acct=thre.acct AND m.thre_iden=thre.iden AND m.from_iden=thre.iden AND m.from_name<>'' ORDER BY m.time_sent DESC LIMIT 1) WHERE acct=? AND grpz=0 AND name='' AND EXISTS(SELECT 1 FROM mess m WHERE m.acct=thre.acct AND m.thre_iden=thre.iden AND m.from_iden=thre.iden AND m.from_name<>'');";
pub fn thrNames(sto: *st.Stor, convs: []const brid.Conv) !void { for (convs) |cnv| { if (cnv.name.len == 0) continue; var stm = try sto.dbzz.prep("UPDATE thre SET name=? WHERE acct=? AND iden=? AND name<>?;"); defer stm.fini(); try stm.bindText(1, cnv.name); try stm.bindText(2, sto.acct); try stm.bindText(3, cnv.id); try stm.bindText(4, cnv.name); _ = try stm.step(); } }
pub fn thrFill(sto: *st.Stor) !void { var stm = try sto.dbzz.prep(FILL); defer stm.fini(); try stm.bindText(1, sto.acct); _ = try stm.step(); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
