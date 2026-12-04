// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Walk a folder and split it into files to pack and entries to skip
// Flo: iterate each folder > skip by dir name, file name or extension > plain files only > size check > sort by path
// I/O: root folder + Conf > Plan (rela paths with "/", sizes); never writes
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const logz = @import("lo-logz-line.zig");
const CF = .{ .deep = 64 };
pub const Item = struct { rela: []const u8, size: u64 };
pub const Skip = struct { rela: []const u8, why: []const u8 };
pub const Plan = struct { items: []Item, skips: []Skip };
fn eqCase(aaa: []const u8, bbb: []const u8) bool { return std.ascii.eqlIgnoreCase(aaa, bbb); }
pub fn skipWhy(conf: cfgz.Conf, name: []const u8, isdr: bool) ?[]const u8 { if (isdr) return if (cfgz.inLis(conf.skip_dirz, name)) "skipped folder" else null; if (cfgz.inLis(conf.skip_nams, name)) return "skipped file name"; for (conf.skip_extz) |extz| { if (name.len > extz.len and eqCase(name[name.len - extz.len ..], extz)) return "skipped extension"; } return null; }
fn lessItem(_: void, aaa: Item, bbb: Item) bool { return std.mem.order(u8, aaa.rela, bbb.rela) == .lt; }
fn lessSkip(_: void, aaa: Skip, bbb: Skip) bool { return std.mem.order(u8, aaa.rela, bbb.rela) == .lt; }
fn stepz(allo: std.mem.Allocator, iozz: std.Io, dirz: std.Io.Dir, pref: []const u8, conf: cfgz.Conf, itms: *std.ArrayList(Item), skps: *std.ArrayList(Skip), deep: usize) !void { if (deep > CF.deep) return; var iter = dirz.iterate(); while (try iter.next(iozz)) |ent| { const rela = if (pref.len == 0) try allo.dupe(u8, ent.name) else try std.fmt.allocPrint(allo, "{s}/{s}", .{ pref, ent.name });
switch (ent.kind) { .directory => { if (skipWhy(conf, ent.name, true)) |why| { try skps.append(allo, .{ .rela = rela, .why = why }); continue; } var subz = try dirz.openDir(iozz, ent.name, .{ .iterate = true }); defer subz.close(iozz); try stepz(allo, iozz, subz, rela, conf, itms, skps, deep + 1); }, .file => { if (skipWhy(conf, ent.name, false)) |why| { try skps.append(allo, .{ .rela = rela, .why = why }); continue; } const stat = try dirz.statFile(iozz, ent.name, .{}); if (stat.size > @as(u64, conf.file_maxm) * 1024 * 1024) { logz.logz("walk", .erro, "file is over the size limit", rela, "move it out or raise file_maxm"); return error.TooBigg; } try itms.append(allo, .{ .rela = rela, .size = stat.size }); }, else => try skps.append(allo, .{ .rela = rela, .why = "not a plain file" }) } } }
pub fn plan(allo: std.mem.Allocator, iozz: std.Io, root: []const u8, conf: cfgz.Conf) !Plan { var rdir = std.Io.Dir.cwd().openDir(iozz, root, .{ .iterate = true }) catch return error.NoFold; defer rdir.close(iozz); var itms: std.ArrayList(Item) = .empty; var skps: std.ArrayList(Skip) = .empty; try stepz(allo, iozz, rdir, "", conf, &itms, &skps, 0); std.mem.sort(Item, itms.items, {}, lessItem); std.mem.sort(Skip, skps.items, {}, lessSkip); return .{ .items = itms.items, .skips = skps.items }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
