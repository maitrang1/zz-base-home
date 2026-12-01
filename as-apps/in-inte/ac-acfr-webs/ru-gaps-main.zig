// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Gap report: compare the last site map with the job catalog
// Flo: map rows in the state db > per job: first control name on its page (missing = page drift) > controls no label knows (new things to automate) > counts, lists, exit 3 on drift; matrix = every job with class, cap, proof, page
// I/O: state db + catalog + config (caller) > text or one JSON line; error Drift when a job's first name is not on its mapped page; BadUsage when no map exists yet
// ===================================================================
const std = @import("std"); const task = @import("ru-task-runn.zig"); const jobs = @import("ru-jobs-tabl.zig"); const jrun = @import("ru-jobs-main.zig"); const pack = @import("ut-loca-pack.zig"); const fld = @import("ut-text-fold.zig"); const disp = @import("ru-jobs-disp.zig"); const stat = @import("st-stat-main.zig");
const CF = .{ .maxu = 200 };
pub const Rep = struct { pages: usize, unmapped: u32, drift: []const []const u8, unused: []const []const u8 };
fn firstLab(job: *const jobs.Job) ?jobs.T { for (job.steps) |tpl| { if (tpl.key.len == 0) continue; switch (tpl.op) { .click, .typez, .select, .confirm, .clear => return tpl, else => {} } } return null; }
fn joined(ctx: *task.Ctx, rows: []const stat.Stat.MapRow) ![]const u8 { var out: std.ArrayList(u8) = .empty; for (rows) |rw| { try out.appendSlice(ctx.aren, rw.name); try out.append(ctx.aren, '\n'); } return out.items; }
pub fn compute(ctx: *task.Ctx) !Rep { const paths = try ctx.store.mapPaths(ctx.aren); var drift: std.ArrayList([]const u8) = .empty; var unmapped: u32 = 0;
for (&jobs.JOBS) |*jb| { if (jb.path.len == 0) continue; const tpl = firstLab(jb) orelse continue; const url = jrun.pathOf(ctx, jb, jrun.demoArgs(ctx)) catch continue; const rows = try ctx.store.mapRows(ctx.aren, url); if (rows.len == 0) { unmapped += 1; continue; } const labs = pack.lab(ctx.conf, tpl.key); if (labs.len == 0) continue; if (!(try fld.matchAny(ctx.aren, try joined(ctx, rows), labs))) try drift.append(ctx.aren, try std.fmt.allocPrint(ctx.aren, "{s}: \"{s}\" not on {s}", .{ jb.name, labs[0], url })); }
const known = try pack.allLabs(ctx.aren, ctx.conf); var folded: std.ArrayList([]const u8) = .empty; for (known) |lb| try folded.append(ctx.aren, try fld.foldAlloc(ctx.aren, lb)); var unused: std.ArrayList([]const u8) = .empty;
for (paths) |pth| { for (try ctx.store.mapRows(ctx.aren, pth)) |rw| { if (unused.items.len >= CF.maxu) break; const nam = try fld.foldAlloc(ctx.aren, rw.name); var hit = false; for (folded.items) |kn| { if (std.mem.eql(u8, kn, nam)) { hit = true; break; } } if (!hit) try unused.append(ctx.aren, try std.fmt.allocPrint(ctx.aren, "{s} | {s} | {s}", .{ pth, rw.role, rw.name })); } }
return .{ .pages = paths.len, .unmapped = unmapped, .drift = drift.items, .unused = unused.items }; }
pub fn matrix(ctx: *task.Ctx) void { var ix: usize = 0; while (ix < disp.rowCount()) : (ix += 1) { const rw = disp.rowAt(ctx, ix); task.say(ctx, "{s} | {c} | {s} | {s} | {s}", .{ rw.name, rw.cls, rw.kind, rw.proof, if (rw.page.len > 0) rw.page else "any" }); } }
pub fn gapsRun(ctx: *task.Ctx, sub: []const u8, json: bool) !void { if (std.mem.eql(u8, sub, "matrix")) { matrix(ctx); return; } const rep = try compute(ctx); if (rep.pages == 0) { task.say(ctx, "no site map yet: run ac-acfr-webs map first", .{}); return error.BadUsage; }
if (json) { task.say(ctx, "{s}", .{try std.json.Stringify.valueAlloc(ctx.aren, rep, .{})}); } else { task.say(ctx, "gaps: {d} pages mapped, {d} jobs on unmapped pages, {d} drift, {d} controls no label knows", .{ rep.pages, rep.unmapped, rep.drift.len, rep.unused.len }); for (rep.drift) |ln| task.say(ctx, "DRIFT {s}", .{ln}); for (rep.unused) |ln| task.say(ctx, "NEW   {s}", .{ln}); }
if (rep.drift.len > 0) return error.Drift; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
