// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The one send path: validate, guard, dry-run, pending, call once, result
// Flo: build body + hash > check ledger state > guards > dry-run stops > write pend > one vendor call > write sent, fail or unsu
// I/O: Sctx + Offe (caller) > Outc; ledger file grows by 0 (dry) or 2 lines (live)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const offz = @import("ru-offe-load.zig"); const guar = @import("ru-post-guar.zig"); const ledg = @import("st-ledg-file.zig"); const body = @import("nt-gbpz-body.zig"); const base = @import("nt-vend-base.zig"); const gbpz = @import("nt-gbpz-call.zig"); const outb = @import("nt-outb-writ.zig");
pub const Stat = enum { done, dry, sent, fail, unsu, blok };
pub const Outc = struct { keyz: []const u8, stat: Stat, code: []const u8 = "", msgz: []const u8 = "", name: []const u8 = "", halt: bool = false };
pub const Sctx = struct { vctx: base.Vctx, ledz: std.ArrayList(ledg.Entr), ledp: []const u8, mill: i64, live: bool };
fn blokOf(keyz: []const u8, code: []const u8, msgz: []const u8) Outc { return .{ .keyz = keyz, .stat = .blok, .code = code, .msgz = msgz }; }
fn vendCall(sctx: *Sctx, loca: cfgz.Loca, keyz: []const u8, payl: []const u8) base.Resu { if (std.mem.eql(u8, sctx.vctx.conf.vend_pick_main, "gbpz")) return gbpz.post(sctx.vctx, loca, payl); return outb.post(sctx.vctx, keyz, payl); }
fn writz(sctx: *Sctx, entr: ledg.Entr) !void { try ledg.append(sctx.vctx.allo, sctx.vctx.iozz, sctx.vctx.dirz, sctx.ledp, entr); try sctx.ledz.append(sctx.vctx.allo, entr); }
pub fn sendOne(sctx: *Sctx, offe: offz.Offe) !Outc { const allo = sctx.vctx.allo; const conf = sctx.vctx.conf; const keyz = try offz.keyzOf(allo, offe); const payl = try body.bodyBuil(allo, offe); var hbuf: [16]u8 = undefined; const hash = try allo.dupe(u8, ledg.hashOf(&hbuf, payl));
if (ledg.latest(sctx.ledz.items, keyz)) |prev| { if (std.mem.eql(u8, prev.stat, ledg.SENT)) { if (std.mem.eql(u8, prev.hash, hash)) return .{ .keyz = keyz, .stat = .done, .name = prev.name, .msgz = "already posted" }; return blokOf(keyz, "chan", "offer changed after posting; give the new text a new idzz"); } if (std.mem.eql(u8, prev.stat, ledg.PEND) or std.mem.eql(u8, prev.stat, ledg.UNSU)) return blokOf(keyz, "unsu", "earlier post has no clear answer; check the profile, then run sett"); }
const caps = ledg.capUse(sctx.ledz.items, offe.loca, sctx.mill, conf.zone_offs_mins); const verd = guar.check(conf, offe, sctx.mill, caps); if (!verd.pass) return blokOf(keyz, verd.code, verd.why); if (!sctx.live) return .{ .keyz = keyz, .stat = .dry, .msgz = "would post" };
const loca = cfgz.locaFind(conf, offe.loca) orelse return blokOf(keyz, "loca", "loca is not in loca_list"); try writz(sctx, .{ .keyz = keyz, .stat = ledg.PEND, .hash = hash, .tims = sctx.mill, .loca = offe.loca }); const resu = vendCall(sctx, loca, keyz, payl);
switch (resu.kind) { .okay => { try writz(sctx, .{ .keyz = keyz, .stat = ledg.SENT, .hash = hash, .tims = sctx.mill, .loca = offe.loca, .name = resu.name }); return .{ .keyz = keyz, .stat = .sent, .name = resu.name }; }, .fail => { try writz(sctx, .{ .keyz = keyz, .stat = ledg.FAIL, .hash = hash, .tims = sctx.mill, .loca = offe.loca, .msgz = resu.msgz }); return .{ .keyz = keyz, .stat = .fail, .code = resu.code, .msgz = resu.msgz, .halt = resu.halt }; }, .unsu => { try writz(sctx, .{ .keyz = keyz, .stat = ledg.UNSU, .hash = hash, .tims = sctx.mill, .loca = offe.loca, .msgz = resu.msgz }); return .{ .keyz = keyz, .stat = .unsu, .code = resu.code, .msgz = resu.msgz, .halt = true }; } } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
