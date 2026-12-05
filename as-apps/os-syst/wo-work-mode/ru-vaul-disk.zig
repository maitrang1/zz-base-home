// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Vault disk side: scan secr, base hashes, safe writes
// Flo: scan secr (skip list, size cap, safe names) > sha256 > base mani read/write > atomic .part write > losers moved or written under <repo trash>/_secr (the one zz-dele-auto, never one in secr), never deleted
// I/O: secr root + lists > Scan {items, data, hold}; files under secr; nothing removed (sy-sync-rule.txt §4)
// ===================================================================
const std = @import("std");
const builtin = @import("builtin");
const plan = @import("ru-vaul-plan.zig");
const tarz = @import("ut-tarz-pack.zig");
const PERM: std.Io.File.Permissions = if (builtin.os.tag == .windows) .default_file else @enumFromInt(0o600);
pub const CF = .{ .tras = "_secr", .part = ".part", .tryz = 99, .shal = 64, .manz = 64 * 1024 * 1024 };
pub const Scan = struct { items: []plan.Item, data: std.StringHashMap([]const u8), hold: [][]const u8 };
fn globMatch(patt: []const u8, text: []const u8) bool {
var pidx: usize = 0;
var tidx: usize = 0;
var star: ?usize = null;
var mark: usize = 0;
while (tidx < text.len) {
if (pidx < patt.len and patt[pidx] == '*') { star = pidx; mark = tidx; pidx += 1; continue; }
if (pidx < patt.len and patt[pidx] == text[tidx]) { pidx += 1; tidx += 1; continue; }
if (star) |spos| { pidx = spos + 1; mark += 1; tidx = mark; continue; }
return false;
}
while (pidx < patt.len and patt[pidx] == '*') pidx += 1;
return pidx == patt.len;
}
pub fn pattMatch(path: []const u8, patt: []const u8) bool {
if (patt.len == 0) return false;
const base = std.fs.path.basenamePosix(path);
if (patt[patt.len - 1] == '/') {
const name = patt[0 .. patt.len - 1];
if (std.mem.startsWith(u8, name, "**/")) { const segm = name[3..]; var iter = std.mem.splitScalar(u8, path, '/'); while (iter.next()) |part| { if (iter.peek() == null) break; if (globMatch(segm, part)) return true; } return false; }
return path.len > name.len and std.mem.startsWith(u8, path, name) and path[name.len] == '/';
}
if (std.mem.indexOfScalar(u8, patt, '*') != null) return if (std.mem.indexOfScalar(u8, patt, '/') != null) globMatch(patt, path) else globMatch(patt, base);
return std.mem.eql(u8, path, patt) or std.mem.eql(u8, base, patt);
}
pub fn listMatch(path: []const u8, list: []const []const u8) bool { for (list) |patt| { if (pattMatch(path, patt)) return true; } return false; }
pub fn shaHex(allo: std.mem.Allocator, data: []const u8) ![]u8 {
var hash: [32]u8 = undefined;
std.crypto.hash.sha2.Sha256.hash(data, &hash, .{});
const hexz = std.fmt.bytesToHex(hash, .lower);
return allo.dupe(u8, &hexz);
}
pub fn scan(allo: std.mem.Allocator, iozz: std.Io, root: []const u8, skip: []const []const u8, maxz: u64) !Scan {
var items: std.ArrayList(plan.Item) = .empty;
var hold: std.ArrayList([]const u8) = .empty;
var data = std.StringHashMap([]const u8).init(allo);
var dirz = std.Io.Dir.cwd().openDir(iozz, root, .{ .iterate = true }) catch |err| switch (err) { error.FileNotFound => return .{ .items = &.{}, .data = data, .hold = &.{} }, else => return err };
defer dirz.close(iozz);
var walk = try dirz.walk(allo);
defer walk.deinit();
while (try walk.next(iozz)) |entr| {
if (entr.kind != .file) continue;
const path = try allo.dupe(u8, entr.path);
std.mem.replaceScalar(u8, path, '\\', '/');
if (listMatch(path, skip)) continue;
if (!tarz.pathSafe(path)) { try hold.append(allo, path); continue; }
const info = entr.dir.statFile(iozz, entr.basename, .{}) catch { try hold.append(allo, path); continue; };
if (info.size > maxz) { try hold.append(allo, path); continue; }
const body = entr.dir.readFileAlloc(iozz, entr.basename, allo, .limited(maxz + 1)) catch { try hold.append(allo, path); continue; };
try items.append(allo, .{ .path = path, .shaz = try shaHex(allo, body), .mtim = info.mtime.toSeconds(), .size = info.size });
try data.put(path, body);
}
return .{ .items = try items.toOwnedSlice(allo), .data = data, .hold = try hold.toOwnedSlice(allo) };
}
pub fn baseRead(allo: std.mem.Allocator, iozz: std.Io, file: []const u8) !std.StringHashMap([]const u8) {
var mapz = std.StringHashMap([]const u8).init(allo);
const text = std.Io.Dir.cwd().readFileAlloc(iozz, file, allo, .limited(CF.manz)) catch |err| switch (err) { error.FileNotFound => return mapz, else => return err };
var iter = std.mem.splitScalar(u8, text, '\n');
while (iter.next()) |line| { const tabz = std.mem.indexOfScalar(u8, line, '\t') orelse continue; if (tabz != CF.shal) continue; try mapz.put(line[tabz + 1 ..], line[0..tabz]); }
return mapz;
}
fn lessStr(_: void, left: []const u8, rigt: []const u8) bool { return std.mem.lessThan(u8, left, rigt); }
pub fn baseWrit(allo: std.mem.Allocator, iozz: std.Io, file: []const u8, mapz: *const std.StringHashMap([]const u8)) !void {
var keys: std.ArrayList([]const u8) = .empty;
var kit = mapz.keyIterator();
while (kit.next()) |key| try keys.append(allo, key.*);
std.mem.sort([]const u8, keys.items, {}, lessStr);
var text: std.ArrayList(u8) = .empty;
for (keys.items) |key| { try text.appendSlice(allo, mapz.get(key).?); try text.append(allo, '\t'); try text.appendSlice(allo, key); try text.append(allo, '\n'); }
try atomWrit(allo, iozz, file, text.items);
}
pub fn atomWrit(allo: std.mem.Allocator, iozz: std.Io, file: []const u8, data: []const u8) !void {
if (std.fs.path.dirname(file)) |parn| try std.Io.Dir.cwd().createDirPath(iozz, parn);
const part = try std.mem.concat(allo, u8, &.{ file, CF.part });
try std.Io.Dir.cwd().writeFile(iozz, .{ .sub_path = part, .data = data, .flags = .{ .permissions = PERM } });
try std.Io.Dir.cwd().rename(part, std.Io.Dir.cwd(), file, iozz);
}
pub fn stamShort(allo: std.mem.Allocator, nowz: i64) ![]u8 {
const secs: std.time.epoch.EpochSeconds = .{ .secs = @intCast(@max(nowz, 0)) };
const yday = secs.getEpochDay().calculateYearDay();
const mday = yday.calculateMonthDay();
const dsec = secs.getDaySeconds();
return std.fmt.allocPrint(allo, "_{d:0>2}{d:0>2}{d:0>2}_{d:0>2}{d:0>2}{d:0>2}", .{ @as(u16, yday.year) % 100, @intFromEnum(mday.month), mday.day_index + 1, dsec.getHoursIntoDay(), dsec.getMinutesIntoHour(), dsec.getSecondsIntoMinute() });
}
fn trasName(allo: std.mem.Allocator, trsh: []const u8, rel: []const u8, stmp: []const u8, tryn: usize) ![]u8 {
const base = try std.fs.path.join(allo, &.{ trsh, CF.tras, rel });
if (tryn == 0) return base;
if (tryn == 1) return std.mem.concat(allo, u8, &.{ base, stmp });
return std.fmt.allocPrint(allo, "{s}{s}-{d}", .{ base, stmp, tryn });
}
pub fn asideMove(allo: std.mem.Allocator, iozz: std.Io, root: []const u8, trsh: []const u8, rel: []const u8, stmp: []const u8) ![]u8 {
const from = try std.fs.path.join(allo, &.{ root, rel });
var tryn: usize = 0;
while (tryn < CF.tryz) : (tryn += 1) {
const dest = try trasName(allo, trsh, rel, stmp, tryn);
if (std.fs.path.dirname(dest)) |parn| try std.Io.Dir.cwd().createDirPath(iozz, parn);
std.Io.Dir.cwd().renamePreserve(from, std.Io.Dir.cwd(), dest, iozz) catch |err| switch (err) { error.PathAlreadyExists => continue, else => return err };
return dest;
}
return error.PathAlreadyExists;
}
pub fn asideWrit(allo: std.mem.Allocator, iozz: std.Io, trsh: []const u8, rel: []const u8, data: []const u8, stmp: []const u8) ![]u8 {
var tryn: usize = 0;
while (tryn < CF.tryz) : (tryn += 1) {
const dest = try trasName(allo, trsh, rel, stmp, tryn);
if (std.fs.path.dirname(dest)) |parn| try std.Io.Dir.cwd().createDirPath(iozz, parn);
std.Io.Dir.cwd().writeFile(iozz, .{ .sub_path = dest, .data = data, .flags = .{ .exclusive = true, .permissions = PERM } }) catch |err| switch (err) { error.PathAlreadyExists => continue, else => return err };
return dest;
}
return error.PathAlreadyExists;
}
pub fn raceFree(allo: std.mem.Allocator, iozz: std.Io, root: []const u8, rel: []const u8, want: ?plan.Item) !bool {
const path = try std.fs.path.join(allo, &.{ root, rel });
const info = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch |err| switch (err) { error.FileNotFound => return want == null, else => return err };
const item = want orelse return false;
return info.size == item.size and info.mtime.toSeconds() == item.mtim;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
