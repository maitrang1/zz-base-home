// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read pd-prod-data's JSON for cars: the ready car list and one car's form, price and saved folder
// Flo: text > first { > std.json (unknown keys ignored) > rows or miss + media + dir; anything else is CarsJson
// I/O: stdout text of pd-prod-data > Row list, Car, Hist type shared with the ledger
// ===================================================================
const std = @import("std");
pub const Row = struct { code: []const u8, rank: i64 = 0, pric: i64 = 0, titl: []const u8 = "" };
pub const Car = struct { miss: []const []const u8 = &.{}, media: i64 = 0, price: i64 = 0, dir: []const u8 = "", saved: bool = false };
pub const Hist = struct { code: []const u8, stat: []const u8, updt: i64 };
pub const Lst = struct { sale: i64 = 0, rows: []const Row = &.{} };
const Doc = struct { ok: bool = false, sale: i64 = 0, rows: []const Row = &.{} };
fn body(text: []const u8) ![]const u8 { const at = std.mem.findScalar(u8, text, '{') orelse return error.CarsJson; return text[at..]; }
pub fn listRead(allo: std.mem.Allocator, text: []const u8) !Lst { const doc = std.json.parseFromSliceLeaky(Doc, allo, try body(text), .{ .ignore_unknown_fields = true }) catch return error.CarsJson; if (!doc.ok) return error.CarsJson; return .{ .sale = doc.sale, .rows = doc.rows }; }
pub fn carRead(allo: std.mem.Allocator, text: []const u8) !Car { return std.json.parseFromSliceLeaky(Car, allo, try body(text), .{ .ignore_unknown_fields = true }) catch error.CarsJson; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
