// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts and AI setup, no writes, no network, no AI call
// Flo: check db file > open read-only > count items by state, late, AI attempts today, outbox rows > print line or JSON
// I/O: Ctxz (caller) > one stdout document, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const itst = @import("st-repl-item.zig"); const ntfy = @import("st-repl-ntfy.zig"); const aicl = @import("st-repl-aicl.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, ai_on: bool, ai_chain: []const []const u8, ai_today: i64, ai_cap: u32, items: i64, new: i64, draft: i64, sent: i64, drop: i64, late: i64, notify: i64 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { const conf = ctx2.conf; var stat: Stat = .{ .appz = "em-repl-draf", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false, .ai_on = conf.smar_mode_enab, .ai_chain = conf.smar_chai_orde, .ai_today = 0, .ai_cap = conf.smar_call_dayz, .items = 0, .new = 0, .draft = 0, .sent = 0, .drop = 0, .late = 0, .notify = 0 };
if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); const nowz = try ctx3.nowzMill(ctx2); stat.db_have = true; stat.items = try itst.countAll(&dbzz); stat.new = try itst.countStat(&dbzz, "new"); stat.draft = try itst.countStat(&dbzz, "draf"); stat.sent = try itst.countStat(&dbzz, "sent"); stat.drop = try itst.countStat(&dbzz, "drop"); stat.late = try itst.countLate(&dbzz, nowz); stat.ai_today = try aicl.countToday(&dbzz, ctx3.realMill(ctx2)); stat.notify = try ntfy.countAll(&dbzz); }
const plai = try std.fmt.allocPrint(ctx2.allo, "em-repl-draf {s} | {s} | ai {s} ({d}/{d} today) | items {d} | new {d} | draft {d} | sent {d} | drop {d} | late {d} | notify {d} | data {s}", .{ stat.vers, stat.mode, if (stat.ai_on) "on" else "off", stat.ai_today, stat.ai_cap, stat.items, stat.new, stat.draft, stat.sent, stat.drop, stat.late, stat.notify, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
