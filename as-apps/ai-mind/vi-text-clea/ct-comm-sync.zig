// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: sync: clean new Zalo messages into te-text-clea(-<nich>).db; freq: list unknown short abbreviations
// Flo: niche pick (--nich, none = all text) > partner paths > word list > (sync: lock when live) > run > one summary line or JSON document
// I/O: za-zalo-mess st-mess-rawz.db (read-only) > our DB (sync --live only) or a printed top list (freq)
// Run: E:\zz-base-home\as-apps\ai-mind\vi-text-clea\zig-out\bin\vi-text-clea.exe sync [--nich cars] [--live] --conf scratch.json
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const dirs = @import("cf-dirs-main.zig"); const lock = @import("ru-lock-main.zig"); const sync = @import("ru-sync-main.zig"); const freq = @import("ru-sync-freq.zig"); const nk = @import("ru-nich-kind.zig");
fn guardz(ctx2: *ctx3.Ctxz) !void { const args = ctx2.args; if (args.text != null or args.inpf != null or args.outf != null) return error.BadUsage; }
fn pickGet(ctx2: *ctx3.Ctxz) !?nk.Pick { if (ctx2.args.nich.len == 0) return null; return try nk.pickOf(ctx2.conf, ctx2.args.nich); }
pub fn runzSync(ctx2: *ctx3.Ctxz) !u8 { try guardz(ctx2); const args = ctx2.args; const pik = try pickGet(ctx2); const dirz = try dirs.dirsOf(ctx2.allo, ctx2.conf, builtin.os.tag == .windows, ctx2.home, args.nich); const dict = try ctx3.dictGet(ctx2);
var held: ?lock.Lock = null; if (args.live) held = try lock.take(ctx2.allo, ctx2.iozz, dirz.data); defer if (held) |*hld| hld.release();
const repo = try sync.syncRun(.{ .allo = ctx2.allo, .iozz = ctx2.iozz, .srcz = dirz.srcz, .outz = dirz.outz, .conf = ctx2.conf, .dict = dict, .nich = pik, .live = args.live });
const plai = try std.fmt.allocPrint(ctx2.allo, "{s} | {s} | lines {d} kept {d} recl {d} empty {d} gate {d} big {d} changed {d} ext {d} warn {d} redo {d} | rowi {d} > {d} | out {s}", .{ if (args.live) "live" else "dry-run", repo.prof, repo.lines, repo.kept, repo.recl, repo.skip_empty, repo.skip_gate, repo.skip_big, repo.changed, repo.ext, repo.warn, repo.redo, repo.from_rowi, repo.to_rowi, dirz.outz }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, repo, plai)); return 0; }
pub fn runzFreq(ctx2: *ctx3.Ctxz) !u8 { try guardz(ctx2); const args = ctx2.args; if (args.live) return error.BadUsage; const pik = try pickGet(ctx2); const dirz = try dirs.dirsOf(ctx2.allo, ctx2.conf, builtin.os.tag == .windows, ctx2.home, args.nich); const dict = try ctx3.dictGet(ctx2);
const resu = try freq.freqRun(.{ .allo = ctx2.allo, .srcz = dirz.srcz, .conf = ctx2.conf, .dict = dict, .nich = pik, .gatz = args.gatz }); var plai: std.ArrayList(u8) = .empty; try plai.appendSlice(ctx2.allo, try std.fmt.allocPrint(ctx2.allo, "freq | {s} | messages {d} | {s} {d} {s}", .{ if (args.gatz) "gate" else if (args.nich.len > 0) args.nich else "all", resu.rows, if (args.gatz) "words" else "unknown abbreviations", resu.top.len, if (args.gatz) "(in the niche's threads, messages its words miss; 3-16 letters, no accents)" else "(vowel-less, 2-6 letters)" })); for (resu.top) |item| try plai.appendSlice(ctx2.allo, try std.fmt.allocPrint(ctx2.allo, "\n{s} {d}", .{ item.tok, item.cnt })); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, resu, plai.items)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
