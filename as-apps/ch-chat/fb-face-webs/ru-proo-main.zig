// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Proof level per job: mock, fixture, live
// Flo: level kept in meta (pf_<job>) > raised by a good run on the real site or by the owner (verify) > never lowered > counts for status
// I/O: Ctx + job name (caller) > level 0 mock, 1 fixture, 2 live; counts; text name
// ===================================================================
const std = @import("std"); const task = @import("ru-task-runn.zig"); const jobs = @import("ru-jobs-tabl.zig"); const type_ = @import("ru-jobs-type.zig");
const CF = .{ .pref = "pf_", .real = "facebook.com", .maxz = 2 };
pub const Cnt = struct { jobs: u32, mock: u32, fixture: u32, live: u32 };
pub fn nameOf(lvl: i64) []const u8 { return switch (lvl) { 1 => "fixture", 2 => "live", else => "mock" }; }
pub fn parse(txt: []const u8) ?i64 { if (std.mem.eql(u8, txt, "fixture")) return 1; if (std.mem.eql(u8, txt, "live")) return 2; return null; }
fn keyOf(ctx: *task.Ctx, name: []const u8) ![]const u8 { return std.fmt.allocPrint(ctx.aren, "{s}{s}", .{ CF.pref, name }); }
pub fn levelOf(ctx: *task.Ctx, name: []const u8) i64 { const key = keyOf(ctx, name) catch return 0; const val = ctx.store.metaGet(key) catch return 0; return if (val < 0 or val > CF.maxz) 0 else val; }
pub fn raise(ctx: *task.Ctx, name: []const u8, lvl: i64) !void { if (lvl <= levelOf(ctx, name)) return; try ctx.store.metaSet(try keyOf(ctx, name), lvl); }
pub fn realSite(ctx: *task.Ctx) bool { return std.mem.find(u8, ctx.base, CF.real) != null; }
pub fn ranOk(ctx: *task.Ctx, name: []const u8) void { if (!realSite(ctx)) return; const acts = ctx.mode == .live or ctx.mode == .force; const look = ctx.mode == .read and if (jobs.find(name)) |jb| type_.readOnly(jb) else false; if (!acts and !look) return; raise(ctx, name, 2) catch {}; }
pub fn count(ctx: *task.Ctx, names: []const []const u8) Cnt { var out: Cnt = .{ .jobs = 0, .mock = 0, .fixture = 0, .live = 0 }; for (names) |nam| { out.jobs += 1; switch (levelOf(ctx, nam)) { 1 => out.fixture += 1, 2 => out.live += 1, else => out.mock += 1 } } return out; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
