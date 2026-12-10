// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: the pt-prod-temp sheet that matches a product's proven trim: same brand|model|year, same trim name, engine not in conflict; exactly one, else none (the pt link stays)
// Flo: key (brand|model|year) > each live sheet > its trim name without engine, gear and drive parts > match > the only hit
// I/O: sheets + key + trim + engine (caller) > Sheet or null; pure
// ===================================================================
const std = @import("std"); const sr = @import("st-srcz-read.zig");
const TAIL = [_][]const u8{ "4x2", "4x4", "awd", "4wd", "4matic", "22at", "24at", "14at", "at", "mt" };
const CF = .{ .cc = 1000 };
pub const Key = struct { bran: []const u8, modl: []const u8, year: []const u8, trim: []const u8 = "" };
// "bran|modl|trim|year" > its parts; null = another shape
pub fn keyOf(iden: []const u8) ?Key { var iter = std.mem.splitScalar(u8, iden, '|'); const bran = iter.next() orelse return null; const modl = iter.next() orelse return null; const trim = iter.next() orelse return null; const year = iter.next() orelse return null; return .{ .bran = bran, .modl = modl, .trim = trim, .year = year }; }
fn two(text: []const u8) u32 { return if (text.len >= 2 and std.ascii.isDigit(text[0]) and std.ascii.isDigit(text[1])) @as(u32, text[0] - '0') * 10 + (text[1] - '0') else 0; }
// "25signature" > signature + 25; "platinum204x2" > platinum + 20; "titanium4x2" > titanium
pub fn nameOf(trim: []const u8) struct { name: []const u8, tenz: u32 } { var rest = trim; var tenz: u32 = 0; if (two(rest) > 0 and rest.len > 2 and rest[2] != 'x') { tenz = two(rest); rest = rest[2..]; }
var more = true; while (more) { more = false; for (TAIL) |one| { if (rest.len > one.len and std.mem.endsWith(u8, rest, one)) { rest = rest[0 .. rest.len - one.len]; more = true; } } }
if (rest.len > 2 and two(rest[rest.len - 2 ..]) > 0) { tenz = two(rest[rest.len - 2 ..]); rest = rest[0 .. rest.len - 2]; } return .{ .name = rest, .tenz = tenz }; }
// the driven wheels a sheet name states: "4" (4x4, awd), "2" (4x2) or "" (not stated)
fn drivOf(trim: []const u8) []const u8 { for ([_][]const u8{ "4x4", "awd", "4wd", "4matic" }) |one| { if (std.mem.indexOf(u8, trim, one) != null) return "4"; } return if (std.mem.indexOf(u8, trim, "4x2") != null) "2" else ""; }
// engine size in tenths of a litre: "2.5" > 25; a sheet's cc "2497" > 25
fn tenOf(text: []const u8) u32 { if (text.len == 3 and text[1] == '.' and std.ascii.isDigit(text[0]) and std.ascii.isDigit(text[2])) return @as(u32, text[0] - '0') * 10 + (text[2] - '0'); const cubz = std.fmt.parseInt(u32, text, 10) catch return 0; return if (cubz >= CF.cc) (cubz + 50) / 100 else 0; }
fn flat(allo: std.mem.Allocator, text: []const u8) ![]const u8 { var outp: std.ArrayList(u8) = .empty; for (text) |chr| { if (chr != ' ' and chr != '-') try outp.append(allo, std.ascii.toLower(chr)); } return outp.items; }
pub fn pick(allo: std.mem.Allocator, sheets: []const sr.Sheet, key: Key, trim: []const u8, engn: []const u8, driv: []const u8) !?sr.Sheet { if (trim.len == 0) return null; const want = try flat(allo, trim); const size = tenOf(engn); var hit: ?sr.Sheet = null;
for (sheets) |one| { const got = keyOf(one.spec) orelse continue; if (!std.mem.eql(u8, got.bran, key.bran) or !std.mem.eql(u8, got.modl, key.modl) or !std.mem.eql(u8, got.year, key.year)) continue; const name = nameOf(got.trim); if (!std.mem.eql(u8, name.name, want)) continue; const have = if (name.tenz > 0) name.tenz else tenOf(one.engn); if (size > 0 and have > 0 and size != have) continue; const whel = drivOf(got.trim); if (driv.len > 0 and whel.len > 0 and !std.mem.eql(u8, driv, whel)) continue; if (hit != null) return null; hit = one; } return hit; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
