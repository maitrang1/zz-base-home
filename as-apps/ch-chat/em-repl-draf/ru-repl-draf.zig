// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Draft a batch of items with AI: daily cap, one short transaction per item, never a transaction while AI runs
// Flo: per item: cap check (today's attempts, UTC) > prompt > ask AI (no db lock held) > one transaction: log the attempt + store the draft and notify, or bump the try count, only if the row is unchanged since picked (a person's edit or mark wins)
// I/O: Dbzz + Conf + candidates + an ask function (caller) > one Resu per item (drafted, failed, skipped, capped)
// ===================================================================
const std = @import("std"); const sqli = @import("st-repl-sqli.zig"); const itst = @import("st-repl-item.zig"); const ntfy = @import("st-repl-ntfy.zig"); const aicl = @import("st-repl-aicl.zig"); const prom = @import("ru-repl-prom.zig"); const smar = @import("ru-repl-smar.zig"); const cfgz = @import("cf-conf-load.zig");
pub const Askz = *const fn (std.mem.Allocator, std.Io, cfgz.Conf, []const u8) anyerror!smar.Ansr;
pub const Resu = struct { item: itst.Item, mode: []const u8, tool: []const u8 = "", prom: usize = 0 };
fn oneSave(dbzz: *sqli.Dbzz, item: itst.Item, ansr: ?smar.Ansr, nowz: i64, runx: []const u8) !bool { try dbzz.begi(); errdefer dbzz.roll(); try aicl.insert(dbzz, item.evid, if (ansr) |ans| ans.tool else "-", ansr != null, nowz, runx); var kept = false; if (ansr) |ans| { kept = try itst.setDrafWas(dbzz, item.evid, ans.text, ans.tool, nowz, item.verz) == 1; if (kept) try ntfy.insert(dbzz, .{ .evid = item.evid, .kind = item.kind, .chan = item.chan, .cidz = item.cidz, .stat = "draf", .srcz = ans.tool, .aigz = 1, .timz = nowz, .runz = runx }); } else kept = try itst.bumpTryz(dbzz, item.evid, nowz, item.verz) == 1; try dbzz.comm(); return kept; }
pub fn runz(allo: std.mem.Allocator, iozz: std.Io, dbzz: *sqli.Dbzz, conf: cfgz.Conf, cand: []const itst.Item, askz: Askz, nowz: i64, runx: []const u8) ![]Resu { var outp: std.ArrayList(Resu) = .empty; var capd = false;
for (cand) |item| { if (!capd and try aicl.countToday(dbzz, nowz) >= conf.smar_call_dayz) capd = true; if (capd) { try outp.append(allo, .{ .item = item, .mode = "capped" }); continue; } const text = try prom.promptOf(allo, conf, item);
const ansr: ?smar.Ansr = askz(allo, iozz, conf, text) catch |err3| blkz: { if (err3 == error.AiOff) return err3; break :blkz null; }; const kept = try oneSave(dbzz, item, ansr, nowz, runx); try outp.append(allo, .{ .item = item, .mode = if (!kept) "skipped" else if (ansr != null) "drafted" else "failed", .tool = if (ansr) |ans| ans.tool else "", .prom = text.len }); } return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
