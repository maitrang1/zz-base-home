// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: relay command: the send path's adapter for Zalo groups: group id > group name + account > za-zalo-webs send; exit codes in the send path's terms
// Flo: check id and text > read the group (read-only) > active? > dry-run prints the call > live: run zalo_exec rely_argz > 0 sent, 1 not sent, 2 usage, 3 unsure
// I/O: Ctxz with --gid --text [--live] (sn-send-ledg send_argv) > stdout line; starts za-zalo-webs on --live
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const vali = @import("ru-grou-vali.zig"); const grst = @import("st-grou-grup.zig"); const runn = @import("ru-grou-runn.zig");
const Outp = struct { gid: []const u8, name: []const u8, acct: []const u8, bytes: usize, tool_exit: i64, mode: []const u8 };
pub fn runzRely(ctx2: *ctx3.Ctxz) !u8 { const conf = ctx2.conf; const gidz = try ctx3.reqz(ctx2.args.gidz, "--gid"); try vali.gidzChek(gidz, conf); const text = try ctx3.reqz(ctx2.args.text, "--text"); try vali.textChek(text, conf); if (!ctx3.dbHave(ctx2)) return error.NoGrup; var dbzz = try ctx3.dbOpen(ctx2, .read); const grup = (try grst.findGidz(&dbzz, ctx2.allo, gidz)) orelse { dbzz.close(); return error.NoGrup; }; dbzz.close(); if (!std.mem.eql(u8, grup.stat, "actv")) return error.BadStat;
var outp: Outp = .{ .gid = gidz, .name = grup.name, .acct = grup.acct, .bytes = text.len, .tool_exit = 0, .mode = "dry-run" }; var code: u8 = 0; if (ctx2.args.live) { const argv = try runn.argvOf(ctx2.allo, .{ .exec = conf.zalo_exec, .argz = conf.rely_argz }, .{ .kind = .post, .gidz = gidz, .name = grup.name, .acct = grup.acct, .refz = gidz, .text = text }); outp.tool_exit = runn.exitOf(ctx2.allo, ctx2.iozz, conf.runz_secs_maxz, argv, null); code = runn.relayCode(outp.tool_exit); outp.mode = switch (code) { 0 => "sent", 1 => "not sent", 2 => "not sent (usage)", else => "unsure" }; }
try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outp, try std.fmt.allocPrint(ctx2.allo, "relay | {s} | {s} | acct {s} | {d} B | {s}", .{ outp.gid, outp.name, outp.acct, outp.bytes, outp.mode }))); return code; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
