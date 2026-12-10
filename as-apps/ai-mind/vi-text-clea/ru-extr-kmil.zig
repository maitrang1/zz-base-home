// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the odometer (km or miles) from folded chat text
// Flo: scan numbers > vạn form (7v, 7v4, 1,5 van; a bare 10v only right after odo / chay / di) or plain (12.000 km, 19 ngan km) or odo bare > pick the one value (odo words win a tie) > range check
// I/O: folded lower-case ASCII text (caller) > Km (value, mile flag, warn bits); pure; a clash gives no value
// ===================================================================
const std = @import("std"); const nb = @import("ru-extr-numb.zig");
const CF = .{ .van = 10000, .ngan = 1000, .maxz = 2000000, .kwin = 14, .cmax = 8, .tail = 3, .minb = 1000, .odow = "odo", .kws = @as([]const []const u8, &.{ "odo", "chay", "banh", "di " }), .unit = @as([]const []const u8, &.{ "km", "mile", "miles" }), .thou = @as([]const []const u8, &.{ "ngan", "nghin" }), .lead = @as([]const []const u8, &.{ "odo", "chay", "di" }), .fill = @as([]const []const u8, &.{ "zin", "co", "moi" }) };
pub const Km = struct { val: ?u64 = null, mile: bool = false, warn: u16 = 0 };
const Res = struct { val: u64, mile: bool, end: usize };
const Un = struct { mile: bool, end: usize };
const Cand = struct { res: Res, kw: bool };
const Dist = struct { cnt: u32 = 0, first: Res = .{ .val = 0, .mile = false, .end = 0 } };
fn kwNear(txt: []const u8, at: usize) bool { const lowz = if (at > CF.kwin) at - CF.kwin else 0; const win = txt[lowz..at]; for (CF.kws) |item| { if (std.mem.indexOf(u8, win, item) != null) return true; } return false; }
fn unitAfter(txt: []const u8, pos: usize) ?Un { const wrd = nb.unitAt(txt, pos) orelse return null; if (!nb.inSet(wrd.word, CF.unit)) return null; if (std.mem.eql(u8, wrd.word, "km") and wrd.end + 1 < txt.len and txt[wrd.end] == '/' and txt[wrd.end + 1] == 'h') return null; return .{ .mile = wrd.word[0] == 'm', .end = wrd.end }; }
fn wordBack(txt: []const u8, at: usize) []const u8 { var end = at; while (end > 0 and (txt[end - 1] == ' ' or txt[end - 1] == ':' or txt[end - 1] == '=')) end -= 1; var beg = end; while (beg > 0 and nb.isLett(txt[beg - 1])) beg -= 1; return txt[beg..end]; }
// odo, chạy or đi right before the number (one filler word allowed): then a bare v is vạn, not an engine trim
fn leadBy(txt: []const u8, at: usize) bool { var word = wordBack(txt, at); if (nb.inSet(word, CF.fill)) word = wordBack(txt, @intFromPtr(word.ptr) - @intFromPtr(txt.ptr)); return nb.inSet(word, CF.lead); }
fn vanForm(txt: []const u8, num: nb.Num, lead: bool) ?Res { var pos = num.end; var spaced = false; if (pos < txt.len and txt[pos] == ' ') { spaced = true; pos += 1; } const wrd = nb.wordAt(txt, pos) orelse return null; var isvan = false; var rest: []const u8 = "";
if (std.mem.startsWith(u8, wrd.word, "van")) { isvan = true; rest = wrd.word[3..]; } else if (wrd.word[0] == 'v' and (!spaced or nb.inSet(wrd.word[1..], CF.unit))) { rest = wrd.word[1..]; } else return null;
var cur = wrd.end; var mile = false; var hasu = false; if (rest.len > 0) { if (!nb.inSet(rest, CF.unit)) return null; hasu = true; mile = rest[0] == 'm'; }
var tail: u64 = 0; var tlen: usize = 0; if (rest.len == 0 and cur < txt.len and nb.isDig(txt[cur])) { var end = cur; while (end < txt.len and nb.isDig(txt[end])) end += 1; tlen = end - cur; if (tlen > CF.tail or num.frac.len > 0 or num.grp > 0) return null; tail = nb.digVal(txt[cur..end]); cur = end; }
if (!hasu) { if (unitAfter(txt, cur)) |unn| { hasu = true; mile = unn.mile; cur = unn.end; } } if (!hasu and !isvan and !lead) return null;
var valu = nb.scale(num, CF.van) orelse return null; if (tlen > 0) { var div: u64 = 1; for (0..tlen) |_| div *= 10; valu += tail * CF.van / div; } return .{ .val = valu, .mile = mile, .end = cur }; }
fn plainForm(txt: []const u8, num: nb.Num) ?Res { var pos = num.end; var mult: u64 = 1; if (nb.unitAt(txt, pos)) |wrd| { if (nb.inSet(wrd.word, CF.thou)) { mult = CF.ngan; pos = wrd.end; } } const uni = unitAfter(txt, pos) orelse return null; var valu: u64 = 0;
if (mult > 1) { valu = nb.scale(num, mult) orelse return null; } else { if (!(num.sep3 or num.frac.len == 0)) return null; valu = num.thou orelse return null; } return .{ .val = valu, .mile = uni.mile, .end = uni.end }; }
fn odoBare(txt: []const u8, from: usize) ?Res { const pos = nb.skipSeps(txt, from); const num = nb.numAt(txt, pos) orelse return null; if (unitAfter(txt, num.end) != null) return null; if (!(num.sep3 or num.frac.len == 0)) return null; const valu = num.thou orelse return null; if (valu < CF.minb) return null; return .{ .val = valu, .mile = false, .end = num.end }; }
fn distinct(cands: []const Cand, kwonly: bool) Dist { var outp: Dist = .{}; for (cands) |item| { if (kwonly and !item.kw) continue; if (outp.cnt == 0) { outp.first = item.res; outp.cnt = 1; } else if (outp.first.val != item.res.val or outp.first.mile != item.res.mile) outp.cnt += 1; } return outp; }
pub fn kmRun(txt: []const u8) Km { var cands: [CF.cmax]Cand = undefined; var cnt: usize = 0; var idx: usize = 0;
while (idx < txt.len) { if (nb.numStart(txt, idx)) { const num = nb.numAt(txt, idx) orelse { idx += 1; continue; }; const got = vanForm(txt, num, leadBy(txt, idx)) orelse plainForm(txt, num); if (got) |res| { if (cnt < CF.cmax) { cands[cnt] = .{ .res = res, .kw = kwNear(txt, idx) }; cnt += 1; } } idx = if (got) |res| res.end else num.end; continue; }
if (txt[idx] == CF.odow[0] and std.mem.startsWith(u8, txt[idx..], CF.odow) and (idx == 0 or !nb.isLett(txt[idx - 1])) and !(idx + CF.odow.len < txt.len and nb.isLett(txt[idx + CF.odow.len]))) { if (odoBare(txt, idx + CF.odow.len)) |res| { if (cnt < CF.cmax) { cands[cnt] = .{ .res = res, .kw = true }; cnt += 1; } } } idx += 1; }
var outp: Km = .{}; if (cnt == 0) return outp; var pick = distinct(cands[0..cnt], false); if (pick.cnt > 1) pick = distinct(cands[0..cnt], true); if (pick.cnt != 1) { outp.warn = nb.warnBit("km_multi"); return outp; } if (pick.first.val > CF.maxz) { outp.warn = nb.warnBit("km_range"); return outp; } outp.val = pick.first.val; outp.mile = pick.first.mile; return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
