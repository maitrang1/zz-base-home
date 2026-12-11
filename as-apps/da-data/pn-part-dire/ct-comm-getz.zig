// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: get and list commands: read one partner or a page of partners
// Flo: open db read-only > find by id or email, or page by status > print line(s) or JSON
// I/O: Ctxz (caller) > stdout document; NotFound if the partner is missing
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const rows = @import("st-part-rows.zig"); const upse = @import("ru-part-upse.zig"); const erro = @import("er-erro-type.zig");
const Lout = struct { count: usize, partners: []const ctx3.Pout };
const STAT = [_][]const u8{ "pending", "active", "suspended", "deleted" };
pub fn runzGetz(ctx2: *ctx3.Ctxz) !u8 { if (ctx2.args.sele.len == 0) return erro.usag("view needs", "a partner id or email"); if (!ctx3.dbHave(ctx2)) return error.NotFound; var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); const part = (try upse.findSele(&dbzz, ctx2.allo, ctx2.args.sele)) orelse return error.NotFound; try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, try ctx3.poutMake(ctx2.allo, part), try std.fmt.allocPrint(ctx2.allo, "{s} | fold {s} | meta {s}", .{ try ctx3.partLine(ctx2.allo, part), part.fold, part.meta }))); return 0; }
pub fn statOkay(text: []const u8) bool { for (STAT) |item| { if (std.mem.eql(u8, item, text)) return true; } return false; }
pub fn runzList(ctx2: *ctx3.Ctxz) !u8 { const conf = ctx2.conf; const limz = ctx2.args.limz orelse conf.list_rows_dflt; if (limz == 0 or limz > conf.list_rows_maxz) return erro.usag("--limit must be 1 to list_rows_maxz:", "check aa-conf-main.json"); const stat = ctx2.args.stat orelse ""; if (stat.len > 0 and !statOkay(stat)) return erro.usag("--stat must be pending, active, suspended or deleted:", stat); var list: []rows.Part = &.{}; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); list = try rows.listPage(&dbzz, ctx2.allo, stat, ctx2.args.find, ctx2.args.skip, limz); } var outs: std.ArrayList(ctx3.Pout) = .empty; var plan: std.ArrayList(u8) = .empty; try plan.appendSlice(ctx2.allo, try std.fmt.allocPrint(ctx2.allo, "{d} partner(s)", .{list.len})); for (list) |part| { try outs.append(ctx2.allo, try ctx3.poutMake(ctx2.allo, part)); try plan.append(ctx2.allo, '\n'); try plan.appendSlice(ctx2.allo, try ctx3.partLine(ctx2.allo, part)); } try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, Lout{ .count = list.len, .partners = outs.items }, plan.items)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
