// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Rule copy: one product's facts > slot values (shown names, price in words, odo, gear, code, contact, sheet slots) > title (parts) and caption (ru-copy-capt) per channel template; an electric car uses titl_elec and capt_elec; caps in characters
// Flo: Fact + niche > slotVals > fill each template line > cut at the channel cap (UTF-8 safe) > Draft; hashOf = the input fingerprint (facts + templates + words)
// I/O: Fact + Nich + Chan (caller) > Draft text (arena owned); pure, no disk, no clock
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const ttlz = @import("ru-copy-titl.zig");
const CF = .{ .mill = 1_000_000, .half = 500_000, .yemn = 1940, .step = 1000 };
// the checked pt-prod-temp sheet of the product (exact match only; a fall-back sheet = empty): raw codes and numbers as the sheet holds them
pub const Spec = struct { iden: []const u8 = "", fall: bool = false, trim: []const u8 = "", gear: []const u8 = "", fuel: []const u8 = "", engn: []const u8 = "", seat: []const u8 = "", owne: []const u8 = "", kwhz: []const u8 = "", body: []const u8 = "", driv: []const u8 = "", orig: []const u8 = "", same: []const u8 = "" };
// one product as pm-prod-mast holds it; pric = the public price, 0 = none; trim + engn = proven from the posts ("" = unproven, they win over the sheet); unit = km or mile
pub const Fact = struct { priv: []const u8 = "", publ: []const u8 = "", stat: []const u8 = "", bran: []const u8 = "", modl: []const u8 = "", year: i64 = 0, kmzz: i64 = 0, unit: []const u8 = "km", gear: []const u8 = "", pric: i64 = 0, text: []const u8 = "", trim: []const u8 = "", engn: []const u8 = "", spec: Spec = .{} };
pub const Draft = struct { titl: []const u8 = "", capt: []const u8 = "", scri: []const u8 = "" };
pub const Vals = [cfgz.SLOT.len][]const u8;
// a product without brand or model, or with a year outside 1940 to next year, is too thin to write about
pub fn thin(fact: Fact, yeat: i64) bool { return fact.bran.len == 0 or fact.modl.len == 0 or fact.year < CF.yemn or fact.year > yeat; }
// next year (the newest model year a car may carry) from the clock in milliseconds
pub fn yearTop(nowz: i64) i64 { const secs: u64 = @intCast(@max(@divFloor(nowz, 1000), 0)); return @as(i64, std.time.epoch.EpochSeconds.getEpochDay(.{ .secs = secs }).calculateYearDay().year) + 1; }
fn hasDigit(text: []const u8) bool { for (text) |chr| { if (std.ascii.isDigit(chr)) return true; } return false; }
// name_map first (lowercase key); else letters+digits = upper case (cx5 > CX5), plain word = first letter up (toyota > Toyota)
pub fn nameNice(allo: std.mem.Allocator, nich: cfgz.Nich, word: []const u8) ![]const u8 { if (word.len == 0) return ""; const lowr = try std.ascii.allocLowerString(allo, word); if (nich.name_map.map.get(lowr)) |show| return show; const outp = try allo.dupe(u8, lowr); if (hasDigit(outp)) { for (outp) |*chr| chr.* = std.ascii.toUpper(chr.*); return outp; } outp[0] = std.ascii.toUpper(outp[0]); return outp; }
// 1.234.567 style
pub fn groupDots(allo: std.mem.Allocator, valu: i64) ![]const u8 { const rawz = try std.fmt.allocPrint(allo, "{d}", .{@max(valu, 0)}); var outp: std.ArrayList(u8) = .empty; for (rawz, 0..) |chr, indx| { if (indx > 0 and (rawz.len - indx) % 3 == 0) try outp.append(allo, '.'); try outp.append(allo, chr); } return outp.items; }
// 2_250_000_000 > "2 tỷ 250 triệu" · 725_000_000 > "725 triệu" · 1_000_000_000 > "1 tỷ" · 0 > pric_none · under a million > grouped digits
pub fn pricText(allo: std.mem.Allocator, nich: cfgz.Nich, pric: i64) ![]const u8 { if (pric <= 0) return nich.pric_none; if (pric < CF.mill) return groupDots(allo, pric); const mill = @divFloor(pric + CF.half, CF.mill); const bill = @divFloor(mill, 1000); const rest = @mod(mill, 1000); if (bill == 0) return std.fmt.allocPrint(allo, "{d} {s}", .{ mill, nich.word_mill }); if (rest == 0) return std.fmt.allocPrint(allo, "{d} {s}", .{ bill, nich.word_bill }); return std.fmt.allocPrint(allo, "{d} {s} {d} {s}", .{ bill, nich.word_bill, rest, nich.word_mill }); }
pub fn kmzzText(allo: std.mem.Allocator, kmzz: i64, unit: []const u8) ![]const u8 { if (kmzz <= 0) return ""; const shown = if (ttlz.isMile(unit)) @divFloor(ttlz.kmOf(kmzz, unit) + CF.step - 1, CF.step) * CF.step else kmzz; return std.fmt.allocPrint(allo, "{s} km", .{try groupDots(allo, shown)}); }
pub fn slotVals(allo: std.mem.Allocator, nich: cfgz.Nich, fact: Fact) !Vals { const modl = try nameNice(allo, nich, fact.modl); return .{ try nameNice(allo, nich, fact.bran), modl, if (fact.year > 0) try std.fmt.allocPrint(allo, "{d}", .{fact.year}) else "", try kmzzText(allo, fact.kmzz, fact.unit), try pricText(allo, nich, fact.pric), if (fact.gear.len > 0) try nameNice(allo, nich, fact.gear) else "", fact.publ, nich.cont_line, if (fact.trim.len > 0) fact.trim else if (fact.spec.trim.len > 0) try ttlz.trimText(allo, nich, fact.spec.trim, modl) else "", try ttlz.mapWord(allo, nich.fuel_mapz, try ttlz.fuelOf(allo, fact.spec.fuel, fact.text)), try ttlz.engnText(allo, if (fact.engn.len > 0) fact.engn else fact.spec.engn), try ttlz.seatText(allo, fact.spec.seat), try ttlz.vanzText(allo, fact.kmzz, fact.unit), try ttlz.pinoOf(allo, fact.spec.owne, fact.text), try ttlz.battText(allo, fact.spec.kwhz), "", "", "", "" }; }
// title flavour: gear = the sheet's abbreviation (MT AT ...), pric = 799triệu | 3.799tỷ | titl_none; captions keep the long words
// the seller's gear word as a sheet code, "" when it is not one
pub fn gearCode(raw: []const u8) []const u8 { const trim = std.mem.trim(u8, raw, " "); for ([_][2][]const u8{ .{ "at", "auto" }, .{ "mt", "manu" }, .{ "cvt", "cvt" }, .{ "dct", "dct" }, .{ "amt", "amt" } }) |one| { if (std.ascii.eqlIgnoreCase(trim, one[0])) return one[1]; } return ""; }
pub fn titlVals(allo: std.mem.Allocator, nich: cfgz.Nich, fact: Fact) !Vals { var vals = try slotVals(allo, nich, fact); vals[slotAt("gear").?] = try ttlz.mapWord(allo, nich.gear_mapz, fact.spec.gear); vals[slotAt("pric").?] = try ttlz.pricTitl(allo, nich, fact.pric); return vals; }
// an electric car (sheet fuel elec) gets titl_elec when the channel has one
pub fn titlOf(chan: cfgz.Chan, fact: Fact) []const u8 { return if (chan.titl_elec.len > 0 and std.ascii.eqlIgnoreCase(fact.spec.fuel, "elec")) chan.titl_elec else chan.titl; }
pub fn slotAt(word: []const u8) ?usize { for (cfgz.SLOT, 0..) |one, indx| { if (std.mem.eql(u8, one, word)) return indx; } return null; }
// one piece of a template: every slot filled, or null (the piece is dropped)
pub fn lineFill(allo: std.mem.Allocator, line: []const u8, vals: Vals) !?[]const u8 { var outp: std.ArrayList(u8) = .empty; var indx: usize = 0; while (std.mem.indexOfScalarPos(u8, line, indx, '{')) |open| { const shut = std.mem.indexOfScalarPos(u8, line, open, '}') orelse break; const slot = slotAt(line[open + 1 .. shut]) orelse return error.BadConfig; if (vals[slot].len == 0) return null; try outp.appendSlice(allo, line[indx..open]); try outp.appendSlice(allo, vals[slot]); indx = shut + 1; } try outp.appendSlice(allo, line[indx..]); return outp.items; }
// a title: every part between spaces is filled, or dropped when one of its slots is empty (odo{vanz}v, {seat}chỗ ...); parts join with one space
pub fn fillTitl(allo: std.mem.Allocator, tmpl: []const u8, vals: Vals) ![]const u8 { var outp: std.ArrayList(u8) = .empty; var iter = std.mem.tokenizeAny(u8, tmpl, " \n\t\r"); while (iter.next()) |part| { const done = (try lineFill(allo, part, vals)) orelse continue; if (done.len == 0) continue; if (outp.items.len > 0) try outp.append(allo, ' '); try outp.appendSlice(allo, done); } return outp.items; }
pub fn cpLen(text: []const u8) usize { var cntz: usize = 0; for (text) |byte| { if (byte & 0xC0 != 0x80) cntz += 1; } return cntz; }
// first maxz characters, never splits a UTF-8 letter
pub fn cpCut(text: []const u8, maxz: usize) []const u8 { var cntz: usize = 0; for (text, 0..) |byte, indx| { if (byte & 0xC0 != 0x80) { if (cntz == maxz) return std.mem.trimEnd(u8, text[0..indx], " \n"); cntz += 1; } } return text; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
