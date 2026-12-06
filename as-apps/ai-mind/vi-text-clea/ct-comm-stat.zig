// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only, no writes, no network, shows which steps are on
// Flo: load config + word list > count words > print line or JSON
// I/O: Ctxz (caller) > one stdout document, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const cfgz = @import("cf-conf-load.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, tone_styl: []const u8, mojb_enab: bool, char_enab: bool, comp_enab: bool, stre_minz: u32, punc_maxz: u32, teen_enab: bool, teen_rows: u32, spac_enab: bool, line_keep: u32, sync_ready: bool };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { const cnf = ctx2.conf; var rows: u32 = 0; if (cnf.teen_enab) { const dict = try ctx3.dictGet(ctx2); rows = dict.count(); } const stat: Stat = .{ .appz = "vi-text-clea", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .tone_styl = cnf.tone_styl, .mojb_enab = cnf.mojb_enab, .char_enab = cnf.char_enab, .comp_enab = cnf.comp_enab, .stre_minz = cnf.stre_minz, .punc_maxz = cnf.punc_maxz, .teen_enab = cnf.teen_enab, .teen_rows = rows, .spac_enab = cnf.spac_enab, .line_keep = cnf.line_keep, .sync_ready = cfgz.partReady(cnf) };
const plai = try std.fmt.allocPrint(ctx2.allo, "vi-text-clea {s} | {s} | mojb {} char {} comp {} | tone {s} | stre {d} punc {d} | teen {} rows {d} | spac {} | sync {s} | data {s}", .{ stat.vers, stat.mode, stat.mojb_enab, stat.char_enab, stat.comp_enab, stat.tone_styl, stat.stre_minz, stat.punc_maxz, stat.teen_enab, stat.teen_rows, stat.spac_enab, if (stat.sync_ready) "ready" else "partner not set", stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
