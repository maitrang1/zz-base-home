// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The whole clean-up in one fixed order, every step switchable in the config, counts per step
// Flo: decode > mojibake > chars > compose > tone place > stretch > punctuation > teencode > spaces > encode
// I/O: UTF-8 text + Conf + Dict (caller) > Resu {cleaned text, counts per step, changed} (arena owned)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const utf8 = @import("ec-utf8-code.zig"); const mojb = @import("ec-mojb-fixz.zig"); const spac = @import("ru-text-spac.zig"); const tone = @import("ru-text-tone.zig"); const stre = @import("ru-text-stre.zig"); const teen = @import("ru-text-teen.zig"); const dicz = @import("st-teen-dict.zig");
pub const Steps = struct { bad: u32 = 0, mojb: u32 = 0, char: u32 = 0, comp: u32 = 0, tone: u32 = 0, stre: u32 = 0, punc: u32 = 0, teen: u32 = 0, spac: u32 = 0 };
pub const Resu = struct { text: []const u8, steps: Steps, changed: bool };
pub fn toneStyl(name: []const u8) tone.Styl { if (std.mem.eql(u8, name, "new")) return .new; if (std.mem.eql(u8, name, "old")) return .old; return .none; }
pub fn cleaRun(allo: std.mem.Allocator, conf: cfgz.Conf, dict: *const dicz.Dict, input: []const u8) !Resu { var stp: Steps = .{}; var cps = try utf8.decode(allo, input, conf.utf8_keep, &stp.bad);
if (conf.mojb_enab) cps = try mojb.mojbFix(allo, cps, &stp.mojb); if (conf.char_enab) cps = try spac.charFix(allo, cps, &stp.char); if (conf.comp_enab) cps = try tone.compose(allo, cps, &stp.comp); cps = try tone.placeTone(allo, cps, toneStyl(conf.tone_styl), &stp.tone);
cps = try stre.streFix(allo, cps, conf.stre_minz, &stp.stre); cps = try stre.puncFix(allo, cps, conf.punc_maxz, &stp.punc); if (conf.teen_enab) cps = try teen.teenFix(allo, cps, dict, &stp.teen); if (conf.spac_enab) cps = try spac.spacFix(allo, cps, conf.line_keep, &stp.spac);
const text = try utf8.encode(allo, cps); return .{ .text = text, .steps = stp, .changed = !std.mem.eql(u8, text, input) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
