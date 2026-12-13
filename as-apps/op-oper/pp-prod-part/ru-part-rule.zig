// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pure rules: one product field > category value, range labels, value counts, code matching
// Flo: field by name > trim > range label (price, year) > "unknown" when empty; tally sorts by count then value
// I/O: values (caller) > strings (arena owned); no disk
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const src = @import("st-srcz-read.zig");
pub const UNKN = "unknown";
pub const Tally = struct { valu: []const u8, cntz: u32 };
fn eq(one: []const u8, two: []const u8) bool { return std.mem.eql(u8, one, two); }
fn text(valu: []const u8) []const u8 { const cut = std.mem.trim(u8, valu, " \t\r\n"); return if (cut.len == 0) UNKN else cut; }
// edges 500, 800: below = "<500", between = "500-799", from the last up = "800+"
pub fn bandOf(allo: std.mem.Allocator, valu: i64, cate: cfgz.Cate) ![]const u8 { if (valu <= 0) return UNKN; const edges = cate.band_list; if (edges.len == 0) return std.fmt.allocPrint(allo, "{d}", .{valu}); const unit = @divFloor(valu, cate.unit); var indx: usize = 0; while (indx < edges.len and unit >= edges[indx]) indx += 1; if (indx == 0) return std.fmt.allocPrint(allo, "<{d}", .{edges[0]}); if (indx == edges.len) return std.fmt.allocPrint(allo, "{d}+", .{edges[indx - 1]}); return std.fmt.allocPrint(allo, "{d}-{d}", .{ edges[indx - 1], edges[indx] - 1 }); }
// group and spec:<field> are joined by the caller, everything else is a product field
pub fn fieldOf(allo: std.mem.Allocator, prod: src.Prod, cate: cfgz.Cate) ![]const u8 { const from = cate.from; if (eq(from, "price")) return bandOf(allo, prod.pric, cate); if (eq(from, "year")) return bandOf(allo, prod.year, cate); if (eq(from, "seller")) return text(prod.seller); if (eq(from, "bran")) return text(prod.bran); if (eq(from, "modl")) return text(prod.modl); if (eq(from, "stat")) return text(prod.stat); if (eq(from, "trim")) return text(prod.trim); if (eq(from, "engn")) return text(prod.engn); return UNKN; }
pub fn clean(valu: []const u8) []const u8 { return text(valu); }
fn more(_: void, one: Tally, two: Tally) bool { if (one.cntz != two.cntz) return one.cntz > two.cntz; return std.mem.lessThan(u8, one.valu, two.valu); }
pub fn tally(allo: std.mem.Allocator, valz: []const []const u8) ![]const Tally { var seen: std.StringArrayHashMapUnmanaged(u32) = .empty; for (valz) |one| { const got = try seen.getOrPut(allo, one); if (!got.found_existing) got.value_ptr.* = 0; got.value_ptr.* += 1; } var outp: std.ArrayList(Tally) = .empty; for (seen.keys(), seen.values()) |valu, cntz| try outp.append(allo, .{ .valu = valu, .cntz = cntz }); std.mem.sort(Tally, outp.items, {}, more); return outp.items; }
fn flat(buff: []u8, code: []const u8) ?[]const u8 { var lenz: usize = 0; for (code) |chr| { if (chr == '_' or chr == '-' or chr == ' ') continue; if (lenz == buff.len) return null; buff[lenz] = std.ascii.toLower(chr); lenz += 1; } return buff[0..lenz]; }
// a typed code matches a stored one: case, '_', '-' and spaces are ignored
pub fn codeSame(typed: []const u8, have: []const u8) bool { var one: [64]u8 = undefined; var two: [64]u8 = undefined; const left = flat(&one, typed) orelse return false; const righ = flat(&two, have) orelse return false; return left.len > 0 and eq(left, righ); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
