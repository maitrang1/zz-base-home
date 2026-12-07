// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: outb command: page the outbox by cursor
// Flo: open db read-only if present > rows after the cursor > one JSON per line, or one page doc with next
// I/O: Ctxz (--after, --limit) > stdout JSON lines or one JSON page
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const ntfy = @import("st-link-ntfy.zig");
const Item = struct { seqz: i64, kind: []const u8, ord: []const u8, chan: []const u8, cid: []const u8, amnt: i64, paid: i64, url: []const u8, text: []const u8, at_ms: i64 };
const Page = struct { items: []const Item, next: i64 };
pub fn runzOutb(ctx2: *ctx3.Ctxz) !u8 { var lisz: std.ArrayList(Item) = .empty; var lasz: i64 = ctx2.args.afte; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); for (try ntfy.listAfter(&dbzz, ctx2.allo, ctx2.args.afte, ctx3.limzOf(ctx2, ctx2.conf.outb_rows_maxz, ctx2.conf.outb_rows_maxz))) |row| { try lisz.append(ctx2.allo, .{ .seqz = row.seqz, .kind = row.kind, .ord = row.ordr, .chan = row.chan, .cid = row.cidz, .amnt = row.amnt, .paid = row.paid, .url = row.urlz, .text = row.text, .at_ms = row.timz }); lasz = row.seqz; } }
if (ctx2.args.json) { try ctx3.outz(ctx2, try std.json.Stringify.valueAlloc(ctx2.allo, Page{ .items = lisz.items, .next = lasz }, .{})); return 0; } for (lisz.items) |item| try ctx3.outz(ctx2, try std.json.Stringify.valueAlloc(ctx2.allo, item, .{})); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
