// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Turn a view source into sync items: one NDJSON table per listed view
// Flo: per view: read the listed columns > no rows or any error = keep the old Sheet (wait) + warning > fingerprint in memory > live only: write the .ndj under the data folder when it changed
// I/O: source + database folder + data folder (caller) > Out (items with sha/md5, wait paths, bad count, folder the items sit in); dry-run writes nothing
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const scan = @import("ru-scan-tree.zig"); const view = @import("st-view-read.zig"); const hash = @import("ru-hash-file.zig"); const logz = @import("lo-logz-line.zig");
const CF = .{ .dirz = "view", .tail = ".ndj" };
pub const Out = struct { items: []scan.Item = &.{}, wait: []const []const u8 = &.{}, bad: u32 = 0, root: []const u8 = "" };
fn keep(iozz: std.Io, allo: std.mem.Allocator, path: []const u8, data: []const u8) !void { if (std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(data.len + 1))) |old| { if (std.mem.eql(u8, old, data)) return; } else |_| {} try std.Io.Dir.cwd().writeFile(iozz, .{ .sub_path = path, .data = data }); }
pub fn dump(allo: std.mem.Allocator, iozz: std.Io, cfg: cfgz.Conf, src: cfgz.Srcz, dbdir: []const u8, data: []const u8, live: bool) !Out { const root = try std.fs.path.join(allo, &.{ data, CF.dirz, src.namz }); if (live) try std.Io.Dir.cwd().createDirPath(iozz, root); var items: std.ArrayList(scan.Item) = .empty; var wait: std.ArrayList([]const u8) = .empty; var out: Out = .{ .root = root };
for (src.view_list orelse &.{}) |one| { const rel = try std.mem.concat(allo, u8, &.{ one.name, CF.tail }); const path = try std.fs.path.join(allo, &.{ dbdir, one.file }); const res = view.read(allo, try allo.dupeSentinel(u8, path, 0), one, cfg.tabl_maxx_byte, cfg.shee_cell_maxz) catch |err| { if (err == error.OutOfMemory) return err; logz.logz("view", .warn, "view not sent, old Sheet kept", rel, @errorName(err)); out.bad += 1; try wait.append(allo, rel); continue; };
if (res.rows == 0) { logz.logz("view", .warn, "view has no rows, old Sheet kept", rel, "check the view, or remove it from view_list"); out.bad += 1; try wait.append(allo, rel); continue; } if (live) try keep(iozz, allo, try std.fs.path.join(allo, &.{ root, rel }), res.ndj); const sums = hash.hashData(res.ndj); try items.append(allo, .{ .rel = rel, .size = sums.size, .mtim = 0, .sha = try allo.dupe(u8, &sums.sha), .md5 = try allo.dupe(u8, &sums.md5) }); }
out.items = items.items; out.wait = wait.items; return out; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
