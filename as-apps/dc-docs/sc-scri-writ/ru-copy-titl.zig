// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Title slot values: odo in 10.000 km (vanz), price in triệu or tỷ with the unit glued, engine litres, seats, battery kWh, battery owner (rent|own), gear and fuel words from the niche maps
// Flo: raw spec text or number > checked range > short text, or "" (the title part is dropped); vanz, pino, trim and the price never come out empty
// I/O: plain text or numbers + Nich (caller) > text (arena owned); pure, no disk, no clock
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .mill = 1_000_000, .milk = 1000, .mile = 1609, .enmn = 6, .enmx = 80, .btmn = 100, .btmx = 2999, .stmn = 2, .stmx = 60, .cc = 100.0, .nope = [_][]const u8{ "không", "ko", "k", "khong" } };
// the seller's battery words
const BUYZ = [_][]const u8{ "mua pin", "mua đứt pin" };
const RENT = [_][]const u8{ "thuê pin", "pin thuê", "thue pin" };
// the seller's fuel words: only phrases about the car itself, never "tiết kiệm xăng" or "thay dầu"
const GASO = [_][]const u8{ "máy xăng", "bản xăng" };
const DIES = [_][]const u8{ "máy dầu", "bản dầu", "diesel" };
const HYBR = [_][]const u8{ "hybrid" };
// the seller's unit is miles
pub fn isMile(unit: []const u8) bool { return std.ascii.eqlIgnoreCase(unit, "mile") or std.ascii.eqlIgnoreCase(unit, "miles") or std.ascii.eqlIgnoreCase(unit, "mi"); }
// the odometer in km, whatever unit the seller used
pub fn kmOf(kmzz: i64, unit: []const u8) i64 { return if (isMile(unit)) @divFloor(kmzz * CF.mile + 500, CF.milk) else kmzz; }
// odo in vạn (10.000 km) rounded UP to one decimal: 40.000 km > 4.0, 31.250 km > 3.2; no km (0 or less = unknown in pm) = "" and the odo part of the title is dropped; miles are turned into km first
pub fn vanzText(allo: std.mem.Allocator, kmzz: i64, unit: []const u8) ![]const u8 { if (kmzz <= 0) return ""; const kmzs = kmOf(kmzz, unit); const tenz = @divFloor(kmzs + CF.milk - 1, CF.milk); return std.fmt.allocPrint(allo, "{d}.{d}", .{ @divFloor(tenz, 10), @mod(tenz, 10) }); }
// Title Case for the title's own words (words split at a space or "_"): a word with a capital already (e:HEV, GT) is kept; đ becomes Đ
pub fn capWords(allo: std.mem.Allocator, text: []const u8) ![]const u8 { const outp = try allo.dupe(u8, text); var pos: usize = 0; while (pos < outp.len) { var end = pos; var has = false; while (end < outp.len and outp[end] != ' ' and outp[end] != '_') : (end += 1) { if (std.ascii.isUpper(outp[end])) has = true; } if (!has and end > pos) { if (std.mem.startsWith(u8, outp[pos..end], "đ")) { @memcpy(outp[pos..][0.."Đ".len], "Đ"); } else outp[pos] = std.ascii.toUpper(outp[pos]); } pos = end + 1; } return outp; }
// the title's version name: a Vietnamese one (any non-ASCII letter, "Tiêu chuẩn") = trim_none
pub fn trimShow(allo: std.mem.Allocator, nich: cfgz.Nich, trim: []const u8) ![]const u8 { for (trim) |chr| { if (chr >= 0x80) return nich.trim_none; } return capWords(allo, trim); }
// asking price rounded UP to a whole triệu: 799Triệu; 1 tỷ or more = tỷ with 3 decimals: 3.799Tỷ, 1.000Tỷ; no price = titl_none
pub fn pricTitl(allo: std.mem.Allocator, nich: cfgz.Nich, pric: i64) ![]const u8 { if (pric <= 0) return nich.titl_none; const mill = @divFloor(pric + CF.mill - 1, CF.mill); if (mill < CF.milk) return std.fmt.allocPrint(allo, "{d}{s}", .{ mill, try capWords(allo, nich.word_mill) }); return std.fmt.allocPrint(allo, "{d}.{d:0>3}{s}", .{ @divFloor(mill, CF.milk), @as(u64, @intCast(@mod(mill, CF.milk))), try capWords(allo, nich.word_bill) }); }
fn tenOf(raw: []const u8, divz: bool) ?i64 { const trim = std.mem.trim(u8, raw, " "); const valu = std.fmt.parseFloat(f64, trim) catch return null; if (!std.math.isFinite(valu) or valu <= 0) return null; const real = if (divz and valu >= CF.cc) valu / 1000.0 else valu; return @intFromFloat(@round(real * 10.0)); }
fn tenText(allo: std.mem.Allocator, tenz: i64) ![]const u8 { return std.fmt.allocPrint(allo, "{d}.{d}", .{ @divFloor(tenz, 10), @mod(tenz, 10) }); }
// 1998 (cc) or 2.0 (litres) > 2.0; outside 0.6-8.0 = ""
pub fn engnText(allo: std.mem.Allocator, raw: []const u8) ![]const u8 { const tenz = tenOf(raw, true) orelse return ""; if (tenz < CF.enmn or tenz > CF.enmx) return ""; return tenText(allo, tenz); }
// 87.7 > 87.7; 18.64 > 18.6; outside 10.0-299.9 = ""
pub fn battText(allo: std.mem.Allocator, raw: []const u8) ![]const u8 { const tenz = tenOf(raw, false) orelse return ""; if (tenz < CF.btmn or tenz > CF.btmx) return ""; return tenText(allo, tenz); }
// whole seats 2-60 or ""
pub fn seatText(allo: std.mem.Allocator, raw: []const u8) ![]const u8 { const cnt = std.fmt.parseInt(i64, std.mem.trim(u8, raw, " "), 10) catch return ""; if (cnt < CF.stmn or cnt > CF.stmx) return ""; return std.fmt.allocPrint(allo, "{d}", .{cnt}); }
// battery owner from the spec sheet (leased > rent); anything else, even unknown = own
pub fn pinoText(raw: []const u8) []const u8 { return if (std.ascii.eqlIgnoreCase(raw, "leased") or std.ascii.eqlIgnoreCase(raw, "rent")) "rent" else "own"; }
// ASCII lower case plus the capital Vietnamese letters of the battery words
fn pinLow(allo: std.mem.Allocator, text: []const u8) ![]const u8 { const outp = try std.ascii.allocLowerString(allo, text); for ([_][2][]const u8{ .{ "Ê", "ê" }, .{ "Đ", "đ" }, .{ "Ứ", "ứ" }, .{ "Á", "á" }, .{ "Ả", "ả" }, .{ "Ầ", "ầ" }, .{ "Ă", "ă" } }) |one| { _ = std.mem.replace(u8, outp, one[0], one[1], outp); } return outp; }
// "không thuê pin", "ko phải thuê pin": the word before the battery words turns them down
fn denied(before: []const u8) bool { var iter = std.mem.splitBackwardsAny(u8, before, " \t\r\n,.;:+()/-"); while (iter.next()) |word| { if (word.len == 0 or std.mem.eql(u8, word, "phải")) continue; for (CF.nope) |one| { if (std.mem.eql(u8, word, one)) return true; } return false; } return false; }
// one of these words is said somewhere without being turned down
fn said(low: []const u8, words: []const []const u8) bool { for (words) |one| { var pos: usize = 0; while (std.mem.indexOfPos(u8, low, pos, one)) |at| : (pos = at + one.len) { if (!denied(low[0..at])) return true; } } return false; }
// the seller's own words about this car beat the sheet (one per model): bought = own, else rented = rent, else the sheet
pub fn pinoOf(allo: std.mem.Allocator, owne: []const u8, text: []const u8) ![]const u8 { const low = try pinLow(allo, text); if (said(low, &BUYZ)) return "own"; if (said(low, &RENT)) return "rent"; return pinoText(owne); }
// the seller's own fuel words beat the sheet; none, or two different ones = the sheet; an electric or plug-in sheet is never changed
pub fn fuelOf(allo: std.mem.Allocator, fuel: []const u8, text: []const u8) ![]const u8 { if (std.ascii.eqlIgnoreCase(fuel, "elec") or std.ascii.eqlIgnoreCase(fuel, "plug")) return fuel; const low = try pinLow(allo, text); const gaso = said(low, &GASO); const dies = said(low, &DIES); const hybr = said(low, &HYBR); if (hybr) return if (dies) fuel else "hybr"; if (gaso == dies) return fuel; return if (gaso) "gaso" else "dies"; }
// the niche word for a spec code (lowercase key in gear_mapz or fuel_mapz), or "" = dropped
pub fn mapWord(allo: std.mem.Allocator, mapz: cfgz.Name, raw: []const u8) ![]const u8 { if (raw.len == 0) return ""; return mapz.map.get(try std.ascii.allocLowerString(allo, std.mem.trim(u8, raw, " "))) orelse ""; }
fn isGear(word: []const u8) bool { for ([_][]const u8{ "mt", "at", "cvt", "dct", "amt" }) |one| { if (std.ascii.eqlIgnoreCase(word, one)) return true; } return false; }
// an engine size word: 2.0, 1.5L, 2.4l (digits and one dot, optional L)
fn isEngn(word: []const u8) bool { var body = word; if (body.len > 1 and (body[body.len - 1] == 'L' or body[body.len - 1] == 'l')) body = body[0 .. body.len - 1]; if (body.len == 0 or !std.ascii.isDigit(body[0])) return false; var dots: usize = 0; for (body) |chr| { if (chr == '.') dots += 1 else if (!std.ascii.isDigit(chr)) return false; } return dots <= 1; }
fn inModl(modl: []const u8, word: []const u8) bool { var iter = std.mem.tokenizeScalar(u8, modl, ' '); while (iter.next()) |one| { if (std.ascii.eqlIgnoreCase(one, word)) return true; } return false; }
// the sheet's trim cleaned for a title: any non-ASCII letter (a Vietnamese word such as "Tiêu chuẩn") = trim_none; gear words, engine sizes and words of the shown model are cut out (the title has them elsewhere); nothing left = trim_none
pub fn trimText(allo: std.mem.Allocator, nich: cfgz.Nich, raw: []const u8, modl: []const u8) ![]const u8 { const trim = std.mem.trim(u8, raw, " "); for (trim) |chr| { if (chr >= 0x80) return nich.trim_none; } var outp: std.ArrayList(u8) = .empty; var iter = std.mem.tokenizeScalar(u8, trim, ' '); while (iter.next()) |word| { if (isGear(word) or isEngn(word) or inModl(modl, word)) continue; if (outp.items.len > 0) try outp.append(allo, ' '); try outp.appendSlice(allo, word); } if (outp.items.len == 0 or std.ascii.eqlIgnoreCase(outp.items, nich.trim_none)) return nich.trim_none; return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
