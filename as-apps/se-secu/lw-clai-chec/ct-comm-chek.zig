// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: chek: scan one text for banned claims, print the verdict, log an audit row
// Flo: read text (flag/file/stdin) > core.chekText > print doc > dry-run stops here > --live appends one audit row (hash only, no text)
// I/O: Ctxz (caller) > stdout document; --live writes one ndjson row; exit 0 clean, 3 flagged/blocked
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const core = @import("ru-clai-core.zig"); const audi = @import("st-clai-audi.zig"); const lock = @import("ru-lock-main.zig");
const Doc = struct { okay: bool, code: []const u8, hitz: []const core.Hitz, fold: []const u8, byte_coun: u64, dry_run: bool };
pub fn runzChek(ctx2: *ctx3.Ctxz) !u8 { const text = try ctx3.textRead(ctx2); if (!std.unicode.utf8ValidateSlice(text) or text.len == 0 or text.len > ctx2.conf.text_byte_maxz) return error.BadText;
const verd = try core.chekText(ctx2.allo, ctx2.conf, text); const okay = verd.code == .clean;
if (ctx2.args.live) { var lokz = lock.take(ctx2.allo, ctx2.iozz, ctx2.dirz) catch |err3| return if (err3 == error.Locked) err3 else error.AuditBad; defer lokz.release(); const mill = ctx3.nowzMill(ctx2); const line = try audi.rowzMake(ctx2.allo, mill, ctx2.runz, text, verd); try audi.appendRow(ctx2.allo, ctx2.iozz, ctx2.dirz, ctx2.conf.audi_byte_maxz, mill, line); }
const doc: Doc = .{ .okay = okay, .code = @tagName(verd.code), .hitz = verd.hitz, .fold = verd.fold, .byte_coun = text.len, .dry_run = !ctx2.args.live };
var lins: std.ArrayList(u8) = .empty; try lins.appendSlice(ctx2.allo, try std.fmt.allocPrint(ctx2.allo, "{s} | {d} bytes", .{ doc.code, doc.byte_coun }));
for (verd.hitz) |hit| { if (hit.safe) continue; try lins.appendSlice(ctx2.allo, try std.fmt.allocPrint(ctx2.allo, "\n  {s} \"{s}\" at {d}: {s}", .{ hit.sevz, hit.word, hit.posi, hit.note })); }
try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, doc, lins.items));
return if (okay) 0 else 3; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
