// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One fingerprint of everything that shapes the cleaned text, so a DB never mixes two setups
// Flo: pipeline version + step switches + limits + gate + word list (order free) > 64-bit hash > 16 hex chars
// I/O: Conf + Dict + profile flag (caller) > u64 and hex text
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const dicz = @import("st-teen-dict.zig");
pub const PIPV: u32 = 1;
pub const EXTV: u32 = 1;
fn putz(hshz: *std.hash.Wyhash, valu: anytype) void { hshz.update(std.mem.asBytes(&valu)); }
fn putList(hshz: *std.hash.Wyhash, list: []const []const u8) void { putz(hshz, @as(u32, @intCast(list.len))); for (list) |item| { putz(hshz, @as(u32, @intCast(item.len))); hshz.update(item); } }
pub fn cfgHash(conf: cfgz.Conf, dict: *const dicz.Dict, cars: bool) u64 { var hshz = std.hash.Wyhash.init(0); putz(&hshz, PIPV); putz(&hshz, conf.utf8_keep); putz(&hshz, conf.mojb_enab); putz(&hshz, conf.char_enab); putz(&hshz, conf.comp_enab); putz(&hshz, conf.stre_minz); putz(&hshz, conf.punc_maxz); putz(&hshz, conf.teen_enab); putz(&hshz, conf.spac_enab); putz(&hshz, conf.line_keep); putz(&hshz, conf.text_byte_maxz); hshz.update(conf.tone_styl); putz(&hshz, cars); if (cars) { putList(&hshz, conf.cars_thre); putList(&hshz, conf.cars_words); putz(&hshz, EXTV); } putz(&hshz, dicz.dictHash(dict)); return hshz.final(); }
pub fn hexOf(buf: *[16]u8, valu: u64) []const u8 { return std.fmt.bufPrint(buf, "{x:0>16}", .{valu}) catch unreachable; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
