// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One spec value checked by its template row: enum = an allo code or its old word (any case) > the code; intz / decm inside minz-maxz (decimal comma read as a point); boxm LxWxH; text up to lenz; empty or a placeholder word = no value
// Flo: trim > placeholder? empty > by kind > the stored text, or null when it does not fit
// I/O: template row + raw text > value text (arena owned), "" = no value, null = bad; pure
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .lenz = 4000, .nulz = [_][]const u8{ "null", "none", "n/a", "na", "unknown", "-" } };
fn eqi(one: []const u8, two: []const u8) bool { return std.ascii.eqlIgnoreCase(one, two); }
fn inRange(row: cfgz.Tmpl, valu: f64) bool { if (row.minz == 0 and row.maxz == 0) return true; return valu >= @as(f64, @floatFromInt(row.minz)) and valu <= @as(f64, @floatFromInt(row.maxz)); }
fn numClean(allo: std.mem.Allocator, raw: []const u8) ![]u8 { var outp: std.ArrayList(u8) = .empty; for (raw) |chr| { if (chr == ',' or chr == '_' or chr == ' ') continue; try outp.append(allo, chr); } return outp.items; }
fn boxOf(allo: std.mem.Allocator, raw: []const u8) !?[]const u8 { var part: [3]u32 = undefined; var numz: usize = 0; var iter = std.mem.tokenizeAny(u8, raw, "xX* "); while (iter.next()) |toke| { if (numz == 3) return null; part[numz] = std.fmt.parseInt(u32, toke, 10) catch return null; if (part[numz] == 0) return null; numz += 1; } if (numz != 3) return null; return try std.fmt.allocPrint(allo, "{d}x{d}x{d}", .{ part[0], part[1], part[2] }); }
fn textOk(text: []const u8) bool { for (text) |chr| { if (chr < 32 or chr == 127) return false; } return true; }
pub fn check(allo: std.mem.Allocator, row: cfgz.Tmpl, rawz: []const u8) !?[]const u8 { const raw = std.mem.trim(u8, rawz, " \t\r\n"); if (raw.len == 0) return ""; for (CF.nulz) |one| { if (eqi(one, raw)) return ""; } const kind = row.kind;
if (std.mem.eql(u8, kind, "enum")) { for (row.allo) |one| { if (eqi(one, raw)) return one; } for (row.oldv, 0..) |one, ix| { if (eqi(one, raw)) return row.allo[ix]; } return null; }
if (std.mem.eql(u8, kind, "intz")) { const valu = std.fmt.parseInt(i64, try numClean(allo, raw), 10) catch return null; if (!inRange(row, @floatFromInt(valu))) return null; return try std.fmt.allocPrint(allo, "{d}", .{valu}); }
if (std.mem.eql(u8, kind, "decm")) { const text = try allo.dupe(u8, raw); std.mem.replaceScalar(u8, text, ',', '.'); const valu = std.fmt.parseFloat(f64, text) catch return null; if (std.math.isNan(valu) or std.math.isInf(valu) or !inRange(row, valu)) return null; return text; }
if (std.mem.eql(u8, kind, "boxm")) return boxOf(allo, raw);
if (!textOk(raw)) return null; const maxz = if (row.lenz == 0) CF.lenz else row.lenz; if ((std.unicode.utf8CountCodepoints(raw) catch return null) > maxz) return null; return raw; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
