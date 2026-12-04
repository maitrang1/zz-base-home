// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: outb command: the alert outbox, paged by a cursor for the next app (notifier, dashboard)
// Flo: open read-only > alerts after the cursor in order > print one JSON per line, or one page document with the next cursor
// I/O: Ctxz with [--after --limit] (caller) > stdout JSON lines or one JSON document, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const aler = @import("st-tick-aler.zig"); const busi = @import("ru-time-busi.zig");
const Item = struct { seqz: i64, chan: []const u8, cid: []const u8, wait_ms: i64, level: []const u8, elapsed_sec: i64, target_sec: i64, alerted_ms: i64 };
const Page = struct { items: []const Item, next: i64 };
pub fn runzOutb(ctx2: *ctx3.Ctxz) !u8 { const limz: i64 = @min(ctx2.args.limz orelse ctx2.conf.outb_rows_maxz, ctx2.conf.outb_rows_maxz); var lisz: std.ArrayList(Item) = .empty; var lasz: i64 = ctx2.args.afte; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); for (try aler.listAfter(&dbzz, ctx2.allo, ctx2.args.afte, limz)) |row| { try lisz.append(ctx2.allo, .{ .seqz = row.seqz, .chan = row.chan, .cid = row.cidz, .wait_ms = row.wait, .level = busi.levlName(row.levl), .elapsed_sec = @divTrunc(row.elap, 1000), .target_sec = @divTrunc(row.targ, 1000), .alerted_ms = row.timz }); lasz = row.seqz; } }
if (ctx2.args.json) { try ctx3.outz(ctx2, try std.json.Stringify.valueAlloc(ctx2.allo, Page{ .items = lisz.items, .next = lasz }, .{})); return 0; } for (lisz.items) |item| try ctx3.outz(ctx2, try std.json.Stringify.valueAlloc(ctx2.allo, item, .{})); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
