// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Vault per-file plan: near vs far vs base, pure, one version per file
// Flo: sha renames (sync, push) > per-file table by mode (gone on one side + agreed = delete, delete beats edit) > tombstones guard a lost base > clash: newer edit wins, tie or unknown = far > sorted acts + new tombstones
// I/O: near + far items, base hashes, tombstones, mode > Plan {acts, new tombstones}; never touches disk (sy-sync-rule.txt §1-3)
// ===================================================================
const std = @import("std");
pub const Item = struct { path: []const u8, shaz: []const u8, mtim: i64, size: u64 };
pub const Tomb = struct { shaz: []const u8, oldp: []const u8, newp: []const u8 };
pub const Mode = enum { sync, pull, push };
pub const Kind = enum { same, tofar, tonear, wonnear, wonfar, move, drop, dropwon, aside, keep, gone };
pub const Act = struct { kind: Kind, path: []const u8, oldp: []const u8 = "" };
pub const Inpt = struct { near: []const Item, far: []const Item, base: *const std.StringHashMap([]const u8), tombs: []const Tomb, mode: Mode, tiez: i64, minz: u64 };
pub const Plan = struct { acts: []Act, tombs: []Tomb };
const Maps = struct { near: std.StringHashMap(Item), far: std.StringHashMap(Item) };
pub fn kindName(kind: Kind) []const u8 { return switch (kind) { .same => "same", .tofar => "to-far", .tonear => "to-near", .wonnear => "clash-near-won", .wonfar => "clash-far-won", .move => "move", .drop => "drop", .dropwon => "drop-edit-saved", .aside => "tomb-aside", .keep => "tomb-kept", .gone => "gone" }; }
pub fn nearWrite(kind: Kind) bool { return kind == .tonear or kind == .wonfar or kind == .aside; }
pub fn farWrite(kind: Kind) bool { return kind == .tofar or kind == .wonnear or kind == .move or kind == .drop or kind == .dropwon; }
pub fn isDele(kind: Kind) bool { return kind == .drop or kind == .dropwon or kind == .aside; }
fn mapOf(allo: std.mem.Allocator, items: []const Item) !std.StringHashMap(Item) {
var mapz = std.StringHashMap(Item).init(allo);
for (items) |item| try mapz.put(item.path, item);
return mapz;
}
fn tombOf(tombs: []const Tomb, path: []const u8) ?Tomb {
var hitz: ?Tomb = null;
for (tombs) |tomb| { if (std.mem.eql(u8, tomb.oldp, path)) hitz = tomb; }
return hitz;
}
fn lessAct(_: void, left: Act, rigt: Act) bool { return std.mem.lessThan(u8, left.path, rigt.path); }
fn movesFind(allo: std.mem.Allocator, inpt: Inpt, maps: *const Maps, done: *std.StringHashMap(void), acts: *std.ArrayList(Act), tombs: *std.ArrayList(Tomb)) !void {
var olds = std.StringHashMap(std.ArrayList([]const u8)).init(allo);
var news = std.StringHashMap(std.ArrayList([]const u8)).init(allo);
var bit = inpt.base.iterator();
while (bit.next()) |ent| {
const path = ent.key_ptr.*;
const farz = maps.far.get(path) orelse continue;
if (maps.near.contains(path) or !std.mem.eql(u8, farz.shaz, ent.value_ptr.*) or tombOf(inpt.tombs, path) != null) continue;
const gop = try olds.getOrPut(farz.shaz);
if (!gop.found_existing) gop.value_ptr.* = .empty;
try gop.value_ptr.append(allo, path);
}
for (inpt.near) |item| {
if (maps.far.contains(item.path) or inpt.base.contains(item.path) or item.size < inpt.minz) continue;
const gop = try news.getOrPut(item.shaz);
if (!gop.found_existing) gop.value_ptr.* = .empty;
try gop.value_ptr.append(allo, item.path);
}
var oit = olds.iterator();
while (oit.next()) |ent| {
const list = news.get(ent.key_ptr.*) orelse continue;
if (ent.value_ptr.items.len != 1 or list.items.len != 1) continue;
const oldp = ent.value_ptr.items[0];
const newp = list.items[0];
try acts.append(allo, .{ .kind = .move, .path = newp, .oldp = oldp });
try tombs.append(allo, .{ .shaz = ent.key_ptr.*, .oldp = oldp, .newp = newp });
try done.put(oldp, {});
try done.put(newp, {});
}
}
fn renmDupe(inpt: Inpt, maps: *const Maps, item: Item) bool {
for (inpt.tombs) |tomb| {
if (tomb.newp.len == 0 or std.mem.eql(u8, tomb.newp, item.path) or !std.mem.eql(u8, tomb.shaz, item.shaz)) continue;
if (inpt.base.contains(tomb.oldp) and !maps.near.contains(tomb.oldp) and maps.far.contains(tomb.newp)) return true;
}
return false;
}
fn clashKind(inpt: Inpt, near: Item, farz: Item) Kind {
return switch (inpt.mode) { .pull => .wonfar, .push => .wonnear, .sync => if (near.mtim > 0 and farz.mtim > 0 and near.mtim > farz.mtim + inpt.tiez) .wonnear else .wonfar };
}
fn farGone(inpt: Inpt, maps: *const Maps, item: Item, base: ?[]const u8) ?Kind {
const tomb = tombOf(inpt.tombs, item.path);
if (inpt.mode == .push) return if (tomb != null) .keep else .tofar;
if (base != null) return .aside;
if (tomb) |hitz| { if (std.mem.eql(u8, item.shaz, hitz.shaz)) return .aside; }
if (inpt.mode == .pull) return null;
return if (renmDupe(inpt, maps, item)) .aside else .tofar;
}
fn pathKind(inpt: Inpt, maps: *const Maps, path: []const u8) ?Kind {
const near = maps.near.get(path);
const farz = maps.far.get(path);
const base = inpt.base.get(path);
if (near == null and farz == null) return .gone;
if (farz == null) return farGone(inpt, maps, near.?, base);
if (near == null) {
if (base == null or inpt.mode == .pull) return if (inpt.mode == .push) null else .tonear;
return if (std.mem.eql(u8, farz.?.shaz, base.?)) .drop else .dropwon;
}
if (std.mem.eql(u8, near.?.shaz, farz.?.shaz)) return .same;
const nbas = base != null and std.mem.eql(u8, near.?.shaz, base.?);
const fbas = base != null and std.mem.eql(u8, farz.?.shaz, base.?);
if (nbas) return if (inpt.mode == .push) null else .tonear;
if (fbas) return if (inpt.mode == .pull) null else .tofar;
return clashKind(inpt, near.?, farz.?);
}
pub fn plan(allo: std.mem.Allocator, inpt: Inpt) !Plan {
const maps: Maps = .{ .near = try mapOf(allo, inpt.near), .far = try mapOf(allo, inpt.far) };
var acts: std.ArrayList(Act) = .empty;
var tombs: std.ArrayList(Tomb) = .empty;
var done = std.StringHashMap(void).init(allo);
if (inpt.mode != .pull) try movesFind(allo, inpt, &maps, &done, &acts, &tombs);
var seen = std.StringHashMap(void).init(allo);
var all: std.ArrayList([]const u8) = .empty;
for (inpt.near) |item| { if (!(try seen.getOrPut(item.path)).found_existing) try all.append(allo, item.path); }
for (inpt.far) |item| { if (!(try seen.getOrPut(item.path)).found_existing) try all.append(allo, item.path); }
var bit = inpt.base.keyIterator();
while (bit.next()) |key| { if (!(try seen.getOrPut(key.*)).found_existing) try all.append(allo, key.*); }
for (all.items) |path| {
if (done.contains(path)) continue;
const kind = pathKind(inpt, &maps, path) orelse continue;
try acts.append(allo, .{ .kind = kind, .path = path });
if (kind == .drop or kind == .dropwon) try tombs.append(allo, .{ .shaz = maps.far.get(path).?.shaz, .oldp = path, .newp = "" });
}
std.mem.sort(Act, acts.items, {}, lessAct);
return .{ .acts = try acts.toOwnedSlice(allo), .tombs = try tombs.toOwnedSlice(allo) };
}
pub fn tombTidy(allo: std.mem.Allocator, tombs: []const Tomb, live: anytype) ![]Tomb {
var seen = std.StringHashMap(void).init(allo);
var outz: std.ArrayList(Tomb) = .empty;
var indx = tombs.len;
while (indx > 0) { indx -= 1; const tomb = tombs[indx]; if (live.contains(tomb.oldp) or (try seen.getOrPut(tomb.oldp)).found_existing) continue; try outz.append(allo, tomb); }
std.mem.reverse(Tomb, outz.items);
return outz.toOwnedSlice(allo);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
