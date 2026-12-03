// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts, no writes, no network
// Flo: check db file > open read-only > count creators, briefs, scores, events > print line or JSON
// I/O: Ctxz (caller) > one stdout document, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const csto = @import("st-find-cand.zig"); const bsto = @import("st-find-brie.zig"); const ssto = @import("st-find-scor.zig"); const esto = @import("st-find-evnt.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, creators: i64, briefs: i64, scores_new: i64, scores_shor: i64, scores_rejc: i64, events_pending: i64, events_sent: i64 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "kf-kocz-find", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false, .creators = 0, .briefs = 0, .scores_new = 0, .scores_shor = 0, .scores_rejc = 0, .events_pending = 0, .events_sent = 0 }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; stat.creators = try csto.countAll(&dbzz); stat.briefs = try bsto.countAll(&dbzz); const scc = try ssto.counts(&dbzz, ""); stat.scores_new = scc.new; stat.scores_shor = scc.shor; stat.scores_rejc = scc.rejc; const evc = try esto.counts(&dbzz); stat.events_pending = evc.pend; stat.events_sent = evc.sent; }
const plai = try std.fmt.allocPrint(ctx2.allo, "kf-kocz-find {s} | {s} | creators {d} | briefs {d} | scores new {d} shor {d} rejc {d} | events pending {d} sent {d} | data {s}", .{ stat.vers, stat.mode, stat.creators, stat.briefs, stat.scores_new, stat.scores_shor, stat.scores_rejc, stat.events_pending, stat.events_sent, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
