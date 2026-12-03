// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The one write path, call once
// Flo: hash body > check ledger state > guards > dry-run stops > write pend > one vendor call > write sent, fail or unsu
// I/O: Sctx + Jobz (caller) > Outc; ledger file grows by 0 (dry) or 2 lines (live)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const guar = @import("ru-guar-hour.zig"); const ledg = @import("st-ledg-file.zig"); const base = @import("nt-vend-base.zig"); const gbpz = @import("nt-gbpz-call.zig"); const outb = @import("nt-outb-writ.zig"); const hol = @import("ru-hour-load.zig");
pub const Stat = enum { done, dry, sent, fail, unsu, blok };
pub const Outc = struct { keyz: []const u8, stat: Stat, code: []const u8 = "", msgz: []const u8 = "", halt: bool = false };
pub const Jobz = struct { part: guar.Part, payl: []const u8, path: []const u8, quer: []const u8, same: bool = false, week: ?[7][]const hol.Slot = null };
pub const Sctx = struct { vctx: base.Vctx, ledz: std.ArrayList(ledg.Entr), ledp: []const u8, mill: i64, live: bool, auth: []const u8 = "" };
fn blokOf(keyz: []const u8, code: []const u8, msgz: []const u8) Outc { return .{ .keyz = keyz, .stat = .blok, .code = code, .msgz = msgz }; }
fn writz(sctx: *Sctx, entr: ledg.Entr) !void { try ledg.append(sctx.vctx.allo, sctx.vctx.iozz, sctx.vctx.dirz, sctx.ledp, entr); try sctx.ledz.append(sctx.vctx.allo, entr); }
fn vendCall(sctx: *Sctx, keyz: []const u8, jobz: Jobz) base.Resu { if (std.mem.eql(u8, sctx.vctx.conf.vend_pick_main, "gbpz")) return gbpz.patch(sctx.vctx, sctx.auth, jobz.path, jobz.quer, jobz.payl); return outb.post(sctx.vctx, keyz, jobz.payl); }
pub fn keyOf(allo: std.mem.Allocator, loca: []const u8, part: guar.Part) ![]u8 { return std.fmt.allocPrint(allo, "{s}:{s}", .{ loca, guar.tagOf(part) }); }
pub fn sendPart(sctx: *Sctx, loca: cfgz.Loca, jobz: Jobz) !Outc { const allo = sctx.vctx.allo; const conf = sctx.vctx.conf; const keyz = try keyOf(allo, loca.keyz, jobz.part); var hbuf: [16]u8 = undefined; const hash = try allo.dupe(u8, ledg.hashOf(&hbuf, jobz.payl)); const outz = std.mem.eql(u8, conf.vend_pick_main, "outb");
if (ledg.latest(sctx.ledz.items, keyz)) |prev| { if (std.mem.eql(u8, prev.stat, ledg.PEND) or std.mem.eql(u8, prev.stat, ledg.UNSU)) return blokOf(keyz, "unsu", "earlier write has no clear answer; check the profile, then run sett"); if (outz and std.mem.eql(u8, prev.stat, ledg.SENT) and std.mem.eql(u8, prev.hash, hash)) return .{ .keyz = keyz, .stat = .done, .msgz = "already written to the outbox" }; }
const caps = ledg.capUse(sctx.ledz.items, loca.keyz, sctx.mill, conf.zone_offs_mins); const verd = guar.check(conf, jobz.part, jobz.week, caps); if (!verd.pass) return blokOf(keyz, verd.code, verd.why); if (!sctx.live) return .{ .keyz = keyz, .stat = .dry, .msgz = "would write" };
try writz(sctx, .{ .keyz = keyz, .stat = ledg.PEND, .hash = hash, .tims = sctx.mill, .loca = loca.keyz }); const resu = vendCall(sctx, keyz, jobz);
switch (resu.kind) { .okay => { try writz(sctx, .{ .keyz = keyz, .stat = ledg.SENT, .hash = hash, .tims = sctx.mill, .loca = loca.keyz, .name = resu.name }); return .{ .keyz = keyz, .stat = .sent, .msgz = resu.name }; }, .fail => { try writz(sctx, .{ .keyz = keyz, .stat = ledg.FAIL, .hash = hash, .tims = sctx.mill, .loca = loca.keyz, .msgz = resu.msgz }); return .{ .keyz = keyz, .stat = .fail, .code = resu.code, .msgz = resu.msgz, .halt = resu.halt }; }, .unsu => { try writz(sctx, .{ .keyz = keyz, .stat = ledg.UNSU, .hash = hash, .tims = sctx.mill, .loca = loca.keyz, .msgz = resu.msgz }); return .{ .keyz = keyz, .stat = .unsu, .code = resu.code, .msgz = resu.msgz, .halt = true }; } } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
