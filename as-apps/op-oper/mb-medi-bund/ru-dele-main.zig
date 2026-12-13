// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One dele run: every copied file whose first download is older than dele_aged_hour is DELETED for good (owner's exception to never-delete, 2026-12-12), only inside data/<nich>/; its rows are marked gone from disk
// Flo: our DB (none yet = nothing) > guard niche > list files at or before now - age > dry-run stops here > per file: path inside data/<nich>/ ? (else skipped, untouched) > delete > BEGIN mark every row of that file COMMIT; a file already gone from disk is marked too
// I/O: Args (caller) > Repo counts; files and our DB change only when live; sources never
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const ob = @import("st-medi-sqli.zig"); const lk = @import("ru-link-main.zig");
const CF = .{ .hour = 3_600_000 };
// nowz = fixed clock (tests)
pub const Args = struct { allo: std.mem.Allocator, iozz: std.Io, dirs: dirs.Dirs, conf: cfgz.Conf, nich: []const u8, live: bool, nowz: ?i64 = null };
pub const Repo = struct { nich: []const u8, live: bool, built: bool = false, aged_hour: u32 = 0, cutoff: i64 = 0, picked: u32 = 0, deleted: u32 = 0, missing: u32 = 0, skipped: u32 = 0, rows: i64 = 0, byte: i64 = 0, out: []const u8 = "" };
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
// the only paths a delete may touch: <nich>/... with plain names, never up or out
pub fn inside(rela: []const u8, nich: []const u8) bool { if (std.mem.indexOfAny(u8, rela, "\\:") != null) return false; var iter = std.mem.splitScalar(u8, rela, '/'); if (!std.mem.eql(u8, iter.first(), nich)) return false; var deep: usize = 0; while (iter.next()) |part| : (deep += 1) { if (part.len == 0 or std.mem.eql(u8, part, ".") or std.mem.eql(u8, part, "..")) return false; } return deep > 0; }
// null = already gone; else the bytes freed
fn dropOne(a: Args, path: []const u8) !?i64 { const cwdz = std.Io.Dir.cwd(); const stat = cwdz.statFile(a.iozz, path, .{}) catch |err3| { if (err3 == error.FileNotFound) return null; return err3; }; cwdz.deleteFile(a.iozz, path) catch |err3| { if (err3 == error.FileNotFound) return null; return err3; }; return @intCast(stat.size); }
fn nowOf(a: Args) i64 { return a.nowz orelse std.Io.Clock.real.now(a.iozz).toMilliseconds(); }
pub fn deleRun(a: Args) !Repo { try cfgz.nichFind(a.conf, a.nich); var repo: Repo = .{ .nich = a.nich, .live = a.live, .out = a.dirs.outz, .aged_hour = a.conf.dele_aged_hour }; if (!fileHas(a.iozz, a.dirs.outz)) return repo; repo.built = true;
var out = try lk.outOpen(a.allo, a.iozz, a.dirs.outz, a.live); defer out.close(); const prof = try out.metGet(a.allo, "prof"); if (prof.len > 0 and !std.mem.eql(u8, prof, a.nich)) return error.OutSchema; repo.cutoff = nowOf(a) - @as(i64, a.conf.dele_aged_hour) * CF.hour;
const list = try out.deleList(a.allo, repo.cutoff); repo.picked = @intCast(list.len); if (!a.live) return repo;
for (list) |rela| { if (!inside(rela, a.nich)) { repo.skipped += 1; continue; } const natv = try a.allo.dupe(u8, rela); std.mem.replaceScalar(u8, natv, '/', std.fs.path.sep); const path = try std.fs.path.join(a.allo, &.{ a.dirs.data, natv });
if (try dropOne(a, path)) |size| { repo.deleted += 1; repo.byte += size; } else repo.missing += 1;
try out.begin(); errdefer out.rollback(); repo.rows += try out.markDele(rela, nowOf(a)); try out.commit(); } return repo; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
