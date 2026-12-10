// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One dele run: every copied file whose first download is older than dele_aged_hour moves to the zz-dele-auto trash (never deleted here; the trash cleaner deletes it), keeping its path; its rows are marked moved
// Flo: our DB (none yet = nothing) > guard niche > list files at or before now - age > dry-run stops here > per file: rename into the trash (name taken = keep both, _yyMMdd_HHmmss suffix; other drive = copy, re-hash, then remove ours) > BEGIN mark every row of that file COMMIT; a file already gone from disk is marked too
// I/O: Args (caller) > Repo counts; files and our DB change only when live; sources never
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const ob = @import("st-medi-sqli.zig"); const lk = @import("ru-link-main.zig"); const nh = @import("nt-http-down.zig");
const CF = .{ .hour = 3_600_000 };
// nowz = fixed clock (tests)
pub const Args = struct { allo: std.mem.Allocator, iozz: std.Io, dirs: dirs.Dirs, conf: cfgz.Conf, nich: []const u8, live: bool, nowz: ?i64 = null };
pub const Repo = struct { nich: []const u8, live: bool, built: bool = false, aged_hour: u32 = 0, cutoff: i64 = 0, picked: u32 = 0, moved: u32 = 0, clash: u32 = 0, missing: u32 = 0, rows: i64 = 0, byte: i64 = 0, trash: []const u8 = "", out: []const u8 = "" };
const Move = enum { moved, clash, missing };
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
fn sizeOf(iozz: std.Io, path: []const u8) i64 { const st = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return 0; return @intCast(st.size); }
// <stem>_yyMMdd_HHmmss<.ext> in UTC, for a name already taken in the trash
pub fn stamped(allo: std.mem.Allocator, path: []const u8, nowz: i64) ![]const u8 { const secs: std.time.epoch.EpochSeconds = .{ .secs = @intCast(@divFloor(nowz, 1000)) }; const days = secs.getEpochDay().calculateYearDay(); const mody = days.calculateMonthDay(); const dsec = secs.getDaySeconds(); const extz = std.fs.path.extension(path);
return std.fmt.allocPrint(allo, "{s}_{d:0>2}{d:0>2}{d:0>2}_{d:0>2}{d:0>2}{d:0>2}{s}", .{ path[0 .. path.len - extz.len], days.year % 100, mody.month.numeric(), mody.day_index + 1, dsec.getHoursIntoDay(), dsec.getMinutesIntoHour(), dsec.getSecondsIntoMinute(), extz }); }
// rename keeps one copy at all times; across drives: copy, check the bytes match, only then remove ours
fn moveOne(a: Args, srcz: []const u8, dstz: []const u8) !Move { const cwdz = std.Io.Dir.cwd(); if (!fileHas(a.iozz, srcz)) return .missing; try cwdz.createDirPath(a.iozz, std.fs.path.dirname(dstz) orelse "."); var dest = dstz; var clas = false; if (fileHas(a.iozz, dest)) { dest = try stamped(a.allo, dstz, nowOf(a)); clas = true; if (fileHas(a.iozz, dest)) return error.PathAlreadyExists; }
std.Io.Dir.renamePreserve(cwdz, srcz, cwdz, dest, a.iozz) catch |err3| { if (err3 == error.FileNotFound) return .missing; if (err3 == error.PathAlreadyExists) return err3; try std.Io.Dir.copyFile(cwdz, srcz, cwdz, dest, a.iozz, .{ .replace = false }); const one = try nh.hashFile(a.iozz, srcz); const two = try nh.hashFile(a.iozz, dest); if (!std.mem.eql(u8, &one.hash, &two.hash) or one.byte != two.byte) return error.MoveVerify; try cwdz.deleteFile(a.iozz, srcz); }; return if (clas) .clash else .moved; }
fn nowOf(a: Args) i64 { return a.nowz orelse std.Io.Clock.real.now(a.iozz).toMilliseconds(); }
pub fn deleRun(a: Args) !Repo { try cfgz.nichFind(a.conf, a.nich); var repo: Repo = .{ .nich = a.nich, .live = a.live, .out = a.dirs.outz, .trash = a.dirs.trsh, .aged_hour = a.conf.dele_aged_hour }; if (!fileHas(a.iozz, a.dirs.outz)) return repo; repo.built = true;
var out = try lk.outOpen(a.allo, a.iozz, a.dirs.outz, a.live); defer out.close(); const prof = try out.metGet(a.allo, "prof"); if (prof.len > 0 and !std.mem.eql(u8, prof, a.nich)) return error.OutSchema; repo.cutoff = nowOf(a) - @as(i64, a.conf.dele_aged_hour) * CF.hour;
const list = try out.deleList(a.allo, repo.cutoff); repo.picked = @intCast(list.len); if (!a.live) return repo;
for (list) |rela| { const natv = try a.allo.dupe(u8, rela); std.mem.replaceScalar(u8, natv, '/', std.fs.path.sep); const srcz = try std.fs.path.join(a.allo, &.{ a.dirs.data, natv }); const dstz = try std.fs.path.join(a.allo, &.{ a.dirs.trsh, natv }); const size = sizeOf(a.iozz, srcz);
switch (try moveOne(a, srcz, dstz)) { .moved => { repo.moved += 1; repo.byte += size; }, .clash => { repo.moved += 1; repo.clash += 1; repo.byte += size; }, .missing => repo.missing += 1 }
try out.begin(); errdefer out.rollback(); repo.rows += try out.markDele(rela, nowOf(a)); try out.commit(); } return repo; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
