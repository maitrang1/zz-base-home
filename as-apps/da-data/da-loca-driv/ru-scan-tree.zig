// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Walk one source folder: real files only, junk and busy skipped
// Flo: walk selectively (junk folders never entered) > keep regular files > drop junk names > drop files changed in the last quiet seconds > sort by path
// I/O: folder path + junk patterns + clock (caller) > Scan (items with rel path using /, size, mtime ms; busy and junk counts; wait = paths skipped for now); NoSource if the folder is missing
// ===================================================================
const std = @import("std");
pub const Item = struct { rel: []const u8, size: u64, mtim: i64, sha: []const u8 = "", md5: []const u8 = "" };
pub const Scan = struct { items: []Item = &.{}, busy: u32 = 0, junk: u32 = 0, wait: []const []const u8 = &.{} };
pub fn globOk(pat: []const u8, name: []const u8) bool { var pix: usize = 0; var nix: usize = 0; var star: ?usize = null; var mark: usize = 0; while (nix < name.len) { if (pix < pat.len and (pat[pix] == '?' or std.ascii.toLower(pat[pix]) == std.ascii.toLower(name[nix]))) { pix += 1; nix += 1; } else if (pix < pat.len and pat[pix] == '*') { star = pix; mark = nix; pix += 1; } else if (star) |sti| { pix = sti + 1; mark += 1; nix = mark; } else return false; } while (pix < pat.len and pat[pix] == '*') pix += 1; return pix == pat.len; }
pub fn junkOf(junk: []const []const u8, name: []const u8) bool { for (junk) |pat| { if (globOk(pat, name)) return true; } return false; }
fn lessz(_: void, a: Item, b: Item) bool { return std.mem.lessThan(u8, a.rel, b.rel); }
pub fn scanDir(allo: std.mem.Allocator, iozz: std.Io, root: []const u8, junk: []const []const u8, nowms: i64, quie_ms: i64) !Scan { var dirz = std.Io.Dir.cwd().openDir(iozz, root, .{ .iterate = true }) catch |err| { if (err == error.FileNotFound or err == error.NotDir) return error.NoSource; return err; }; defer dirz.close(iozz); var walk = try dirz.walkSelectively(allo); defer walk.deinit(); var out: std.ArrayList(Item) = .empty; var sum: Scan = .{}; var wait: std.ArrayList([]const u8) = .empty;
while (try walk.next(iozz)) |ent| { if (junkOf(junk, ent.basename)) { sum.junk += 1; continue; } if (ent.kind == .directory) { try walk.enter(iozz, ent); continue; } if (ent.kind != .file) { sum.junk += 1; continue; } const rel = try allo.dupe(u8, ent.path); if (std.fs.path.sep != '/') std.mem.replaceScalar(u8, rel, std.fs.path.sep, '/'); const sta = ent.dir.statFile(iozz, ent.basename, .{}) catch { sum.junk += 1; try wait.append(allo, rel); continue; }; const mtim: i64 = @intCast(sta.mtime.toMilliseconds()); if (nowms - mtim < quie_ms) { sum.busy += 1; try wait.append(allo, rel); continue; } try out.append(allo, .{ .rel = rel, .size = sta.size, .mtim = mtim }); }
std.mem.sort(Item, out.items, {}, lessz); sum.items = out.items; sum.wait = wait.items; return sum; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
