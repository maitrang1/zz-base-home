// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One copy of one product for one channel: the draft (title + caption, by the rule templates) and its fingerprint
// Flo: Fact + Nich + Chan > title (ru-copy-tmpl) + caption (ru-copy-capt) > Draft; hashOf = every slot value + templates + caps + seller text
// I/O: Fact + Nich + Chan (caller) > Draft text / 16 hex chars (arena owned); pure, no disk, no clock
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const tmpl = @import("ru-copy-tmpl.zig"); const capt = @import("ru-copy-capt.zig");
const CF = .{ .hexz = 16 };
// a title never comes out empty: all its parts dropped = the default {bran} {modl} {year}; an electric car uses titl_elec and capt_elec; there is no script
pub fn drafOf(allo: std.mem.Allocator, nich: cfgz.Nich, chan: cfgz.Chan, fact: tmpl.Fact) !tmpl.Draft { const tvals = try tmpl.titlVals(allo, nich, fact); const titl = tmpl.cpCut(blkz: { const one = try tmpl.fillTitl(allo, tmpl.titlOf(chan, fact), tvals); break :blkz if (one.len > 0) one else try tmpl.fillTitl(allo, (cfgz.Chan{}).titl, tvals); }, chan.titl_maxz); const cvals = try capt.captVals(allo, nich, fact); return .{ .titl = titl, .capt = tmpl.cpCut(try capt.captFill(allo, capt.captOf(chan, fact), cvals, titl), chan.capt_maxz), .scri = "" }; }
// fingerprint of everything the copy depends on: same hash = nothing to redo
pub fn hashOf(allo: std.mem.Allocator, nich: cfgz.Nich, chan: cfgz.Chan, fact: tmpl.Fact) ![]const u8 { var hash = std.crypto.hash.sha2.Sha256.init(.{}); const vals = try capt.captVals(allo, nich, fact); for (vals) |one| { hash.update(one); hash.update("\x00"); } const tvals = try tmpl.titlVals(allo, nich, fact); for ([_]usize{ tmpl.slotAt("gear").?, tmpl.slotAt("pric").? }) |at| { hash.update(tvals[at]); hash.update("\x00"); } for ([_][]const u8{ chan.titl, chan.titl_elec, chan.capt, chan.capt_elec, chan.scri, fact.text }) |one| { hash.update(one); hash.update("\x00"); } var maxz: [12]u8 = undefined; std.mem.writeInt(u32, maxz[0..4], chan.titl_maxz, .little); std.mem.writeInt(u32, maxz[4..8], chan.capt_maxz, .little); std.mem.writeInt(u32, maxz[8..12], chan.scri_maxz, .little); hash.update(&maxz); var outp: [32]u8 = undefined; hash.final(&outp); const hexz = std.fmt.bytesToHex(outp, .lower); return allo.dupe(u8, hexz[0..CF.hexz]); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
