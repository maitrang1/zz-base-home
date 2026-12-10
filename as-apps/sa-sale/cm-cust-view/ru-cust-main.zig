// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One view build: read the partner directory and the za store (both read-only), link people, save the view (live only)
// Flo: partners > za store > senders + phone texts > custMake > counts > live: one transaction (replace all + run row) | dry-run: nothing saved
// I/O: Ctx (paths, now, live) > Resu; the view DB changes only when live
// ===================================================================
const std = @import("std"); const dirs = @import("cf-dirs-main.zig"); const dr = @import("st-dire-read.zig"); const mr = @import("st-mess-read.zig"); const mk = @import("ru-cust-make.zig"); const st = @import("st-cust-sqli.zig");
pub const Ctx = struct { allo: std.mem.Allocator, iozz: std.Io, dirs: dirs.Dirs, live: bool, nowz: i64 };
pub const Resu = struct { live: bool, both: usize = 0, part: usize = 0, zalo: usize = 0, phon: usize = 0, name: usize = 0, orde: []const u8 = "no orders source yet", out: []const u8, rows: []const mk.Cust = &.{} };
pub fn runzRun(ctx: Ctx) !Resu { const parts = try dr.partList(ctx.allo, ctx.iozz, ctx.dirs.dire); var src = try mr.messOpen(ctx.iozz, ctx.dirs.mess); defer src.close(); const rows = try mk.custMake(ctx.allo, parts, try mr.sendList(ctx.allo, &src), try mr.phonText(ctx.allo, &src)); var resu: Resu = .{ .live = ctx.live, .out = if (ctx.live) ctx.dirs.outz else "(dry-run, nothing saved)", .rows = rows };
for (rows) |one| { if (std.mem.eql(u8, one.kind, "both")) resu.both += 1 else if (std.mem.eql(u8, one.kind, "part")) resu.part += 1 else resu.zalo += 1; if (std.mem.eql(u8, one.link, "phon")) resu.phon += 1 else if (std.mem.eql(u8, one.link, "name")) resu.name += 1; } if (!ctx.live) return resu;
try std.Io.Dir.cwd().createDirPath(ctx.iozz, ctx.dirs.data); var out = try st.Out.open(ctx.allo, ctx.dirs.outz); defer out.close(); try out.save(rows, ctx.nowz, resu.both, resu.part, resu.zalo); return resu; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
