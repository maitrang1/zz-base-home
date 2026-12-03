// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: miss and outb commands: unanswered-question report and the answer outbox
// Flo: open read-only > group misses by cleaned words, or page answered rows after a cursor > print lines or JSON
// I/O: Ctxz (caller) > stdout text (outb plain: one JSON per line) or one JSON document, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const serv = @import("st-rule-serv.zig"); const matc = @import("ru-rule-matc.zig"); const vali = @import("ru-rule-vali.zig");
const Item = struct { seqz: i64, served_ms: i64, rply: matc.Rply };
const Page = struct { items: []const Item, next: i64 };
pub fn runzMiss(ctx2: *ctx3.Ctxz) !u8 { const chan = ctx2.args.chan orelse ""; if (chan.len > 0) _ = try vali.chanFind(chan); const limz: i64 = @min(ctx2.args.limz orelse ctx2.conf.list_rows_dflt, ctx2.conf.list_rows_maxz); var lisz: []serv.Miss = &.{}; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); lisz = try serv.missList(&dbzz, ctx2.allo, chan, limz); } if (ctx2.args.json) { try ctx3.outz(ctx2, try std.json.Stringify.valueAlloc(ctx2.allo, lisz, .{})); return 0; } for (lisz) |row| try ctx3.outz(ctx2, try std.fmt.allocPrint(ctx2.allo, "{s} | {d} time(s) | last {d} | {s}", .{ row.chan, row.cntz, row.lastz, row.mtxt })); try ctx3.outz(ctx2, try std.fmt.allocPrint(ctx2.allo, "{d} unanswered question(s)", .{lisz.len})); return 0; }
pub fn runzOutb(ctx2: *ctx3.Ctxz) !u8 { const limz: i64 = @min(ctx2.args.limz orelse ctx2.conf.outb_rows_maxz, ctx2.conf.outb_rows_maxz); var lisz: std.ArrayList(Item) = .empty; var lasz: i64 = ctx2.args.afte; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); const lins = try serv.listAfter(&dbzz, ctx2.allo, ctx2.args.afte, limz); for (lins) |row| { try lisz.append(ctx2.allo, .{ .seqz = row.seqz, .served_ms = row.timz, .rply = try matc.rplyRead(ctx2.allo, row.outp) }); lasz = row.seqz; } }
if (ctx2.args.json) { try ctx3.outz(ctx2, try std.json.Stringify.valueAlloc(ctx2.allo, Page{ .items = lisz.items, .next = lasz }, .{})); return 0; } for (lisz.items) |item| try ctx3.outz(ctx2, try std.json.Stringify.valueAlloc(ctx2.allo, item, .{})); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
