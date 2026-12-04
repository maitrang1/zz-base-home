// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pure disclosure + contract-term check of one caption
// Flo: fold text > negation hits fail and blind any disclosure inside them > earliest open disclosure must sit in the head (or platform label on) > every must phrase present > no bann phrase > platform in list > date in window > pass only with zero reasons
// I/O: Inpz (conf, campaign terms, text, platform, date, label) > Verd (reasons with offsets into the folded text) > no I/O
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const camz = @import("cf-camp-load.zig"); const fldz = @import("ru-text-fold.zig");
pub const Vcod = enum { pass, fail };
pub const Reas = struct { kind: []const u8, word: []const u8 = "", posi: ?usize = null };
pub const Verd = struct { code: Vcod, fold: []const u8, disc_via: []const u8, disc_posi: ?usize, reas: []const Reas };
pub const Inpz = struct { conf: cfgz.Conf, camp: camz.Camp, text: []const u8, plat: []const u8 = "", date: []const u8, labl: bool = false };
const Span = struct { from: usize, endz: usize };
fn coverd(spans: []const Span, from: usize, endz: usize) bool { for (spans) |span| { if (from < span.endz and endz > span.from) return true; } return false; } // any overlap blinds the disclosure: "not sponsored" never counts as "sponsored"
fn platIn(list: []const []const u8, plat: []const u8) bool { for (list) |item| { if (std.ascii.eqlIgnoreCase(item, plat)) return true; } return false; }
fn negwBefo(hayz: []const u8, atzz: usize, negw: []const []const u8, maxz: u8) ?[]const u8 { var posz = atzz; var coun: u8 = 0; while (coun < maxz) : (coun += 1) { while (posz > 0 and !fldz.wordChar(hayz[posz - 1])) posz -= 1; if (posz == 0) return null; const endz = posz; while (posz > 0 and fldz.wordChar(hayz[posz - 1])) posz -= 1; const word = hayz[posz..endz]; for (negw) |item| { if (std.mem.eql(u8, item, word)) return word; } } return null; } // "ko phải quảng cáo", "not #ad": a negation word up to maxz words before a disclosure cancels it
fn headLenz(allo: std.mem.Allocator, text: []const u8, hayz: []const u8, head: u32) !usize { if (head == 0) return hayz.len; const view = std.unicode.Utf8View.init(text) catch return error.BadText; var iter = view.iterator(); var coun: u32 = 0; while (coun < head) : (coun += 1) { if (iter.nextCodepointSlice() == null) return hayz.len; } return (try fldz.fold(allo, text[0..iter.i])).len; } // head counts raw characters (emoji too), so filler before the disclosure cannot hide it; folding a prefix gives a prefix of the full fold
pub fn chekPost(allo: std.mem.Allocator, inpz: Inpz) !Verd { const hayz = try fldz.fold(allo, inpz.text); var reas: std.ArrayList(Reas) = .empty; var spans: std.ArrayList(Span) = .empty;
for (inpz.conf.nega_list) |nega| { const need = try fldz.fold(allo, nega); const posz = try fldz.phrasePosi(allo, hayz, need); for (posz) |atzz| try spans.append(allo, .{ .from = atzz, .endz = atzz + need.len }); if (posz.len > 0) try reas.append(allo, .{ .kind = "disc_nega", .word = nega, .posi = posz[0] }); }
var negw: std.ArrayList([]const u8) = .empty; for (inpz.conf.negw_list) |word| try negw.append(allo, try fldz.fold(allo, word));
var best: ?usize = null; var bend: usize = 0; var bstw: []const u8 = ""; for (inpz.conf.disc_list) |disc| { const need = try fldz.fold(allo, disc); for (try fldz.phrasePosi(allo, hayz, need)) |atzz| { if (coverd(spans.items, atzz, atzz + need.len)) continue; if (negwBefo(hayz, atzz, negw.items, inpz.conf.negw_maxz)) |word| { try reas.append(allo, .{ .kind = "disc_nega", .word = word, .posi = atzz }); continue; } if (best == null or atzz < best.?) { best = atzz; bend = atzz + need.len; bstw = disc; } break; } }
const hlen = try headLenz(allo, inpz.text, hayz, inpz.conf.disc_head_maxz); var via: []const u8 = "none"; if (inpz.labl) { via = "labl"; } else if (best) |atzz| { if (bend > hlen) { try reas.append(allo, .{ .kind = "disc_late", .word = bstw, .posi = atzz }); } else via = "text"; } else try reas.append(allo, .{ .kind = "disc_miss" }); // the whole phrase must be visible inside the head
for (inpz.camp.must_list) |must| { const need = try fldz.fold(allo, must); if ((try fldz.phrasePosi(allo, hayz, need)).len == 0) try reas.append(allo, .{ .kind = "term_miss", .word = must }); }
for (inpz.camp.bann_list) |bann| { const need = try fldz.fold(allo, bann); const posz = try fldz.phrasePosi(allo, hayz, need); if (posz.len > 0) try reas.append(allo, .{ .kind = "term_bann", .word = bann, .posi = posz[0] }); }
if (inpz.camp.plat_list.len > 0) { if (inpz.plat.len == 0) { try reas.append(allo, .{ .kind = "plat_miss" }); } else if (!platIn(inpz.camp.plat_list, inpz.plat)) try reas.append(allo, .{ .kind = "plat_bad", .word = inpz.plat }); }
const from = inpz.camp.date_from; const till = inpz.camp.date_till; if ((from.len > 0 and std.mem.order(u8, inpz.date, from) == .lt) or (till.len > 0 and std.mem.order(u8, inpz.date, till) == .gt)) try reas.append(allo, .{ .kind = "date_out", .word = inpz.date });
return .{ .code = if (reas.items.len == 0) .pass else .fail, .fold = hayz, .disc_via = via, .disc_posi = best, .reas = reas.items }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
