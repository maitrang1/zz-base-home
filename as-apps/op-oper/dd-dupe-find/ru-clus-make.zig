// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Group listings joined by dupl or same pairs into one product (union-find); mark the lowest valid price of each group pric_lowe
// Flo: union every edge > group id = the earliest listing (then the smallest id) > a group with a sold listing is sold > else: median of priced listings, typo prices (over typo_fact x off) skipped, lowest wins, tie = earliest
// I/O: Membs + Edges + typo factor (caller) > one Grup per listing (allocator owned); pure
// ===================================================================
const std = @import("std");
pub const Memb = struct { iden: []const u8, frst: i64, pric: i64 = 0, sold: bool = false };
pub const Edge = struct { one: usize, two: usize };
// clus = the group's id (its earliest listing), size = listings in it, lowe = this listing has the group's lowest valid price, sold = the group has a sold listing, typo = this price was skipped as a typo
pub const Grup = struct { clus: []const u8, size: u32, lowe: bool = false, sold: bool = false, typo: bool = false };
fn find(prnt: []usize, node: usize) usize { var at = node; while (prnt[at] != at) { prnt[at] = prnt[prnt[at]]; at = prnt[at]; } return at; }
fn first(membs: []const Memb, one: usize, two: usize) bool { if (membs[one].frst != membs[two].frst) return membs[one].frst < membs[two].frst; return std.mem.order(u8, membs[one].iden, membs[two].iden) == .lt; }
fn median(allo: std.mem.Allocator, vals: []const i64) !i64 { if (vals.len == 0) return 0; const copy = try allo.dupe(i64, vals); std.mem.sort(i64, copy, {}, std.sort.asc(i64)); return copy[copy.len / 2]; }
pub fn typoIs(pric: i64, medn: i64, fact: u32) bool { if (pric <= 0 or medn <= 0) return false; return pric > medn * fact or pric * fact < medn; }
pub fn clusMake(allo: std.mem.Allocator, membs: []const Memb, edges: []const Edge, fact: u32) ![]Grup { const prnt = try allo.alloc(usize, membs.len); for (prnt, 0..) |*one, ix| one.* = ix; for (edges) |edge| { const ra = find(prnt, edge.one); const rb = find(prnt, edge.two); if (ra == rb) continue; if (first(membs, ra, rb)) prnt[rb] = ra else prnt[ra] = rb; }
const root = try allo.alloc(usize, membs.len); const size = try allo.alloc(u32, membs.len); @memset(size, 0); const sold = try allo.alloc(bool, membs.len); @memset(sold, false); for (membs, 0..) |memb, ix| { root[ix] = find(prnt, ix); size[root[ix]] += 1; if (memb.sold) sold[root[ix]] = true; }
var outp = try allo.alloc(Grup, membs.len); for (membs, 0..) |_, ix| outp[ix] = .{ .clus = membs[root[ix]].iden, .size = size[root[ix]], .sold = sold[root[ix]] };
var pris: std.ArrayList(i64) = .empty; for (membs, 0..) |_, ri| { if (root[ri] != ri or size[ri] < 2 or sold[ri]) continue; pris.clearRetainingCapacity(); for (membs, 0..) |memb, ix| { if (root[ix] == ri and memb.pric > 0) try pris.append(allo, memb.pric); } const medn = try median(allo, pris.items); var best: ?usize = null;
for (membs, 0..) |memb, ix| { if (root[ix] != ri or memb.pric <= 0) continue; if (typoIs(memb.pric, medn, fact)) { outp[ix].typo = true; continue; } if (best) |bx| { if (memb.pric < membs[bx].pric or (memb.pric == membs[bx].pric and first(membs, ix, bx))) best = ix; } else best = ix; } if (best) |bx| outp[bx].lowe = true; } return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
