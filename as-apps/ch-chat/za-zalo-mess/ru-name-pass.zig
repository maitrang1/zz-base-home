// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One-off names pass: fill blank sender names from the same sender, then re-emit every stored message as an edit line
// Flo: marker check > count > (live) one transaction: fill blank names > add an edit (recl for a recalled one) per message > set marker
// I/O: Stor (caller) > Pass counts; DB only, no browser; dry-run counts only; the marker makes it run once until force
// ===================================================================
const std = @import("std"); const st = @import("st-mess-data.zig");
const CF = .{ .mark = "names_pass" };
const SEL_FILL = "FROM mess a WHERE a.acct=? AND a.from_name='' AND a.from_iden<>'me' AND EXISTS(SELECT 1 FROM mess b WHERE b.acct=a.acct AND b.from_iden=a.from_iden AND b.from_name<>'')";
const UPD_FILL = "UPDATE mess SET from_name=(SELECT b.from_name FROM mess b WHERE b.acct=mess.acct AND b.from_iden=mess.from_iden AND b.from_name<>'' ORDER BY b.time_sent DESC LIMIT 1) WHERE acct=? AND from_name='' AND from_iden<>'me' AND EXISTS(SELECT 1 FROM mess b WHERE b.acct=mess.acct AND b.from_iden=mess.from_iden AND b.from_name<>'');";
const INS_LINE = "INSERT INTO vers(acct, thre_iden, mess_iden, vers, from_iden, from_name, time_sent, kind, text, quot, time_capt) SELECT acct, thre_iden, mess_iden, CASE WHEN kind='recl' THEN 'recl' ELSE 'edit' END, from_iden, from_name, time_sent, kind, text, quot, ? FROM mess WHERE acct=? ORDER BY time_sent, thre_iden, mess_iden;";
pub const Pass = struct { done: bool = false, fill: i64 = 0, lines: i64 = 0, recl: i64 = 0 };
fn cnt(sto: *st.Stor, sqlz: [:0]const u8) !i64 { var stm = try sto.dbzz.prep(sqlz); defer stm.fini(); try stm.bindText(1, sto.acct); _ = try stm.step(); return stm.colInt(0); }
pub fn passRun(sto: *st.Stor, aren: std.mem.Allocator, nowz: i64, live: bool, force: bool) !Pass { if (!force and (try sto.metGet(aren, CF.mark)).len > 0) return .{ .done = true }; var out: Pass = .{}; out.fill = try cnt(sto, "SELECT COUNT(*) " ++ SEL_FILL ++ ";"); out.lines = try cnt(sto, "SELECT COUNT(*) FROM mess WHERE acct=?;"); out.recl = try cnt(sto, "SELECT COUNT(*) FROM mess WHERE acct=? AND kind='recl';"); if (!live) return out;
try sto.begin(); errdefer sto.rollback(); var upd = try sto.dbzz.prep(UPD_FILL); defer upd.fini(); try upd.bindText(1, sto.acct); _ = try upd.step(); var ins = try sto.dbzz.prep(INS_LINE); defer ins.fini(); try ins.bindInt(1, nowz); try ins.bindText(2, sto.acct); _ = try ins.step(); try sto.metSet(CF.mark, try std.fmt.allocPrint(aren, "{d}", .{nowz})); try sto.commit(); return out; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
