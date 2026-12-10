// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The variant key of a spec sheet: brand|model|trim|year, each part lowercase with spaces, dashes, dots, slashes and underscores dropped, brand and model aliases applied, no trim = base
// Flo: norm each part > alias (brand, model) > empty brand/model or a year outside 1950-2100 = no key > join with |
// I/O: Nich + raw parts > Keyz (arena owned) or null; pure
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .base = "base", .yearminz = 1950, .yearmaxz = 2100, .drop = " -._/\t" };
pub const Keyz = struct { iden: []const u8, bran: []const u8, modl: []const u8, trim: []const u8, year: i64 };
// lowercase ASCII, drop separators; other bytes (UTF-8) kept as written
pub fn norm(allo: std.mem.Allocator, raw: []const u8) ![]const u8 { var outp: std.ArrayList(u8) = .empty; for (std.mem.trim(u8, raw, " \t\r\n")) |chr| { if (std.mem.indexOfScalar(u8, CF.drop, chr) != null) continue; try outp.append(allo, std.ascii.toLower(chr)); } return outp.items; }
fn alias(list: []const []const []const u8, word: []const u8) []const u8 { for (list) |pair| { if (std.mem.eql(u8, pair[0], word)) return pair[1]; } return word; }
pub fn make(allo: std.mem.Allocator, nich: cfgz.Nich, bran: []const u8, modl: []const u8, trim: []const u8, year: i64) !?Keyz { const bnrm = alias(nich.bran_alia, try norm(allo, bran)); const mnrm = alias(nich.modl_alia, try norm(allo, modl)); if (bnrm.len == 0 or mnrm.len == 0 or year < CF.yearminz or year > CF.yearmaxz) return null; const tnrm = try norm(allo, trim);
const tkey = if (tnrm.len == 0) CF.base else tnrm; return .{ .iden = try std.fmt.allocPrint(allo, "{s}|{s}|{s}|{d}", .{ bnrm, mnrm, tkey, year }), .bran = bnrm, .modl = mnrm, .trim = tkey, .year = year }; }
// a key typed by hand (spec show <key>): 4 parts, year a number; parts are normalized again
pub fn parse(allo: std.mem.Allocator, nich: cfgz.Nich, text: []const u8) !?Keyz { var part: [4][]const u8 = undefined; var numz: usize = 0; var iter = std.mem.splitScalar(u8, text, '|'); while (iter.next()) |one| { if (numz == 4) return null; part[numz] = one; numz += 1; } if (numz != 4) return null; const year = std.fmt.parseInt(i64, std.mem.trim(u8, part[3], " "), 10) catch return null; return make(allo, nich, part[0], part[1], if (std.mem.eql(u8, std.mem.trim(u8, part[2], " "), CF.base)) "" else part[2], year); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
