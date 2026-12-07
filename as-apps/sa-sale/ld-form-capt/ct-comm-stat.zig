// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts, writes nothing
// Flo: open db read-only if present > count events, leads, outcomes, outbox > one line or JSON
// I/O: Ctxz > stdout line or JSON
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const evst = @import("st-lead-even.zig"); const rows = @import("st-lead-rows.zig"); const ntfy = @import("st-lead-ntfy.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, events: i64, leads: i64, no_email: i64, new: i64, touch: i64, split: i64, refused: i64, notify: i64 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "ld-form-capt", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false, .events = 0, .leads = 0, .no_email = 0, .new = 0, .touch = 0, .split = 0, .refused = 0, .notify = 0 }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; stat.events = try evst.countEven(&dbzz); stat.leads = try rows.countLead(&dbzz); stat.no_email = try rows.countNoml(&dbzz); stat.new = try evst.countStat(&dbzz, "new"); stat.touch = try evst.countStat(&dbzz, "touch"); stat.split = try evst.countStat(&dbzz, "split"); stat.refused = try evst.countStat(&dbzz, "refu"); stat.notify = try ntfy.countAll(&dbzz); }
const plai = try std.fmt.allocPrint(ctx2.allo, "ld-form-capt {s} | {s} | events {d} | leads {d} | no email {d} | new {d} | touch {d} | split {d} | refused {d} | notify {d} | data {s}", .{ stat.vers, stat.mode, stat.events, stat.leads, stat.no_email, stat.new, stat.touch, stat.split, stat.refused, stat.notify, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
