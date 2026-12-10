// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Stable ids (bundle, event, caption key) and the settings fingerprint of a niche DB
// Flo: parts joined with a 0 byte > Wyhash seed 0 > 16 hex chars; fingerprint = split version + every split setting + the niche's sold words
// I/O: text parts / Conf + niche (caller) > hex text (buffer or allocator owned); pure
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
pub const SPLV: u32 = 2;
pub fn hexOf(buf: *[16]u8, valu: u64) []const u8 { return std.fmt.bufPrint(buf, "{x:0>16}", .{valu}) catch unreachable; }
pub fn idOf(allo: std.mem.Allocator, parts: []const []const u8) ![]const u8 { var hshz = std.hash.Wyhash.init(0); for (parts) |one| { hshz.update(one); hshz.update(&.{0}); } var buf: [16]u8 = undefined; return allo.dupe(u8, hexOf(&buf, hshz.final())); }
fn putz(hshz: *std.hash.Wyhash, valu: u32) void { hshz.update(std.mem.asBytes(&valu)); }
// any change here = a different split, so a DB built with other settings refuses to continue (exit 4)
pub fn cfgHash(conf: cfgz.Conf, nich: cfgz.Nich) u64 { var hshz = std.hash.Wyhash.init(0); putz(&hshz, SPLV); putz(&hshz, conf.burs_gap_secs); putz(&hshz, conf.link_gap_secs); putz(&hshz, conf.bund_grac_secs); putz(&hshz, conf.habi_minz); putz(&hshz, conf.habi_pcnt); putz(&hshz, conf.repo_days_maxz); putz(&hshz, @intCast(nich.sold_word.len)); for (nich.sold_word) |one| { hshz.update(one); hshz.update(&.{0}); } return hshz.final(); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
