// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pure claim-check core: scan folded text for banned phrases, skip safe-claim exceptions
// Flo: fold text (case, accents, punctuation) > fold each banned phrase, find every whole-phrase spot > a flag hit inside a folded safe phrase at that spot is safe (bloc never) > worst severity wins > verdict
// I/O: Conf + text (caller) > Verd (hits with offsets into the folded text) > no I/O
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const fldz = @import("ru-text-fold.zig");
pub const Vcod = enum { clean, flagged, blocked };
pub const Hitz = struct { word: []const u8, sevz: []const u8, note: []const u8, posi: usize, safe: bool };
pub const Verd = struct { code: Vcod, fold: []const u8, hitz: []const Hitz };
const Span = struct { from: usize, endz: usize };
fn safeSpans(allo: std.mem.Allocator, conf: cfgz.Conf, hayz: []const u8) ![]Span { var outp: std.ArrayList(Span) = .empty; for (conf.safz_list) |safe| { const need = try fldz.fold(allo, safe); for (try fldz.phrasePosi(allo, hayz, need)) |atzz| try outp.append(allo, .{ .from = atzz, .endz = atzz + need.len }); } return outp.items; }
fn coverd(spans: []const Span, from: usize, endz: usize) bool { for (spans) |span| { if (from >= span.from and endz <= span.endz) return true; } return false; }
fn worstOf(hitz: []const Hitz) Vcod { var sawz = false; for (hitz) |hit| { if (hit.safe) continue; if (std.mem.eql(u8, hit.sevz, "bloc")) return .blocked; sawz = true; } return if (sawz) .flagged else .clean; }
pub fn chekText(allo: std.mem.Allocator, conf: cfgz.Conf, text: []const u8) !Verd { const hayz = try fldz.fold(allo, text); const spans = try safeSpans(allo, conf, hayz); var outp: std.ArrayList(Hitz) = .empty;
for (conf.banz_list) |rule| { const need = try fldz.fold(allo, rule.word); for (try fldz.phrasePosi(allo, hayz, need)) |atzz| try outp.append(allo, .{ .word = rule.word, .sevz = rule.sevz, .note = rule.note, .posi = atzz, .safe = !std.mem.eql(u8, rule.sevz, "bloc") and coverd(spans, atzz, atzz + need.len) }); }
return .{ .code = worstOf(outp.items), .fold = hayz, .hitz = outp.items }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
