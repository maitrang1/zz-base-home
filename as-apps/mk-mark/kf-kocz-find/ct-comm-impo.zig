// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: impo command: bulk import creators from a CSV or JSONL file and score them
// Flo: check flags > lock (live) > open db > load briefs > stream the file in batches > print counts and sample errors
// I/O: Ctxz (caller) > summary on stdout; exit 0, or 3 when some rows were refused
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const batc = @import("ru-impo-batc.zig"); const line = @import("ru-cand-line.zig"); const pass = @import("ru-scor-pass.zig"); const erro = @import("er-erro-type.zig");
pub fn runzImpo(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; const allo = ctx2.allo; if (args.sele.len == 0) return erro.usag("impo needs", "a CSV or JSONL file path"); const fmtz = line.fmtzFrom(args.fmtz, args.sele) catch return erro.usag("cannot tell the file format, use", "--format csv or --format jsonl"); const sizz = args.batc orelse ctx2.conf.impo_batc_rows; if (sizz == 0 or sizz > 100000) return erro.usag("--batch must be 1 to 100000:", "check the value"); _ = std.Io.Dir.cwd().statFile(ctx2.iozz, args.sele, .{}) catch return error.BadFile;
var lckz = try ctx3.lockTake(ctx2); defer if (lckz) |*lk| lk.release(); var dbzz = try ctx3.dbOpen(ctx2, if (args.live) .live else .dry); defer dbzz.close(); const named = try pass.prepAll(allo, &dbzz, args.brie);
const pram: batc.Pram = .{ .gpaz = ctx2.init.gpa, .iozz = ctx2.iozz, .conf = ctx2.conf, .dirz = ctx2.dirz, .path = args.sele, .fmtz = fmtz, .batc = sizz, .live = args.live, .nowz = ctx3.nowzMill(ctx2) }; const outc = try batc.impoRun(pram, &dbzz, named, allo);
var plan: std.ArrayList(u8) = .empty; try plan.appendSlice(allo, try std.fmt.allocPrint(allo, "import | {s} | rows {d} | created {d} updated {d} same {d} older {d} | bad {d} | scores {d} (briefs {d}) | {s}", .{ outc.file, outc.rows, outc.created, outc.updated, outc.same, outc.older, outc.bad, outc.scored, named.len, ctx3.modeWord(ctx2) })); for (outc.sample) |item| { try plan.append(allo, '\n'); try plan.appendSlice(allo, item); } if (outc.errors_file.len > 0) try plan.appendSlice(allo, try std.fmt.allocPrint(allo, "\nall errors: {s}", .{outc.errors_file}));
try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outc, plan.items)); return if (outc.bad > 0) 3 else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
