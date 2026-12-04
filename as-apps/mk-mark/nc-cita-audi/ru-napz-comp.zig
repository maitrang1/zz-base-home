// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Compare wanted name, address, phone with the found ones
// Flo: name and address: fold accents, expand short forms > all words equal = same > a number the business never uses = diff > overlap of the shorter side over the bar and enough words (name 2, address 3) = near, else diff > phone: digits match > empty found = miss > row verdict
// I/O: Conf + wanted Napz + found Napg (caller) > Comp (per field verdict and overlap %); no IO
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const fold = @import("ut-text-fold.zig"); const cite = @import("ru-cite-load.zig"); const pars = @import("ru-page-pars.zig");
const CF = .{ .namw = 2, .adrw = 3 };
pub const Fiel = enum { same, near, diff, miss };
pub const Comp = struct { name: Fiel = .miss, addr: Fiel = .miss, phon: Fiel = .miss, nsim: u32 = 0, asim: u32 = 0 };
const Text = struct { fiel: Fiel, simz: u32 };
fn textOf(allo: std.mem.Allocator, abbr: []const cfgz.Abbr, want: []const u8, got: []const u8, minz: u32, minw: u32) !Text { const gtok = try fold.toks(allo, got, abbr); if (gtok.len == 0) return .{ .fiel = .miss, .simz = 0 }; const wtok = try fold.toks(allo, want, abbr); const simz = fold.over(wtok, gtok); if (fold.simi(wtok, gtok) == 100) return .{ .fiel = .same, .simz = 100 }; if (fold.numLost(wtok, gtok)) return .{ .fiel = .diff, .simz = simz }; return .{ .fiel = if (simz >= minz and fold.uniqOf(gtok) >= minw) .near else .diff, .simz = simz }; }
pub fn phonOf(allo: std.mem.Allocator, want: []const u8, got: []const u8) !Fiel { const gdig = try fold.phon(allo, got); if (gdig.len == 0) return .miss; const wdig = try fold.phon(allo, want); if (wdig.len == 0) return .diff; if (std.mem.indexOf(u8, gdig, wdig) != null) return .same; if (wdig[0] == '0') { const intl = try std.fmt.allocPrint(allo, "84{s}", .{wdig[1..]}); if (std.mem.indexOf(u8, gdig, intl) != null) return .same; } return .diff; }
pub fn comp(allo: std.mem.Allocator, conf: cfgz.Conf, want: cite.Napz, got: pars.Napg) !Comp { const name = try textOf(allo, conf.abbr_list, want.name, got.name, conf.name_simi_minz, CF.namw); const addr = try textOf(allo, conf.abbr_list, want.addr, got.addr, conf.addr_simi_minz, CF.adrw); return .{ .name = name.fiel, .addr = addr.fiel, .phon = try phonOf(allo, want.phon, got.phon), .nsim = name.simz, .asim = addr.simz }; }
pub fn statOf(cmpz: Comp) []const u8 { const all = [_]Fiel{ cmpz.name, cmpz.addr, cmpz.phon }; for (all) |each| { if (each == .diff) return "diff"; } for (all) |each| { if (each == .miss) return "miss"; } return "ok"; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
