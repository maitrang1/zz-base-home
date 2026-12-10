// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: dHash: a gray picture > 9x8 box averages > 64 bits (left cell brighter than its right neighbour = 1); Hamming distance; flat pictures flagged
// Flo: Gray > 72 cell means (each cell at least one pixel) > 8 rows x 8 compares > u64; distance = popcount(a xor b)
// I/O: Gray (caller) > u64; pure, no allocation
// ===================================================================
const std = @import("std"); const jd = @import("im-jpeg-deco.zig");
const CF = .{ .colz = 9, .rowz = 8 };
fn edge(indx: u32, cnt: u32, size: u32) u32 { return @intCast(@as(u64, indx) * size / cnt); }
pub fn dhasOf(gray: jd.Gray) !u64 { if (gray.wide == 0 or gray.high == 0 or gray.pixz.len < @as(usize, gray.wide) * gray.high) return error.BadData; var cell: [CF.rowz][CF.colz]i64 = undefined;
for (0..CF.rowz) |oyzz| { const yone = edge(@intCast(oyzz), CF.rowz, gray.high); const ytwo = @max(yone + 1, edge(@intCast(oyzz + 1), CF.rowz, gray.high)); for (0..CF.colz) |oxzz| { const xone = edge(@intCast(oxzz), CF.colz, gray.wide); const xtwo = @max(xone + 1, edge(@intCast(oxzz + 1), CF.colz, gray.wide)); var summ: i64 = 0; var cntz: i64 = 0; var yy = yone; while (yy < @min(ytwo, gray.high)) : (yy += 1) { var xx = xone; while (xx < @min(xtwo, gray.wide)) : (xx += 1) { summ += gray.pixz[@as(usize, yy) * gray.wide + xx]; cntz += 1; } } cell[oyzz][oxzz] = if (cntz > 0) @divFloor(summ * 16, cntz) else 0; } }
var hash: u64 = 0; for (0..CF.rowz) |oyzz| { for (0..CF.colz - 1) |oxzz| { hash = (hash << 1) | @intFromBool(cell[oyzz][oxzz] > cell[oyzz][oxzz + 1]); } } return hash; }
pub fn hamm(one: u64, two: u64) u32 { return @popCount(one ^ two); }
// a hash with almost no edges (blank, one-color or near-flat picture) says nothing about the item
pub fn flat(hash: u64) bool { const ones = @popCount(hash); return ones <= 2 or ones >= 62; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
