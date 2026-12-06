// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: clea and chek commands: clean one text (--text, --in file, --in -) and print it, or only report if it needs cleaning
// Flo: read the one source (size capped) > run the pipeline > clea prints the text, chek prints counts and exits 3 when anything would change
// I/O: Ctxz (caller) > stdout text or JSON, exit 0 (3 for chek with findings); never writes a file
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const pipe = @import("ru-text-pipe.zig"); const erro = @import("er-erro-type.zig");
const Resp = struct { text: []const u8, changed: bool, steps: pipe.Steps };
fn readSrc(ctx2: *ctx3.Ctxz) ![]const u8 { const maxz: usize = ctx2.conf.text_byte_maxz; const args = ctx2.args; if ((args.text != null) == (args.inpf != null)) return error.BadInpt; if (args.text) |text| { if (text.len > maxz) return error.TooBig; return text; } const path = args.inpf.?;
if (std.mem.eql(u8, path, "-")) { var buf: [4096]u8 = undefined; var rdr = std.Io.File.stdin().readerStreaming(ctx2.iozz, &buf); const byte = rdr.interface.allocRemaining(ctx2.allo, .limited(maxz + 1)) catch |err3| { if (err3 == error.StreamTooLong) return error.TooBig; return err3; }; if (byte.len > maxz) return error.TooBig; return byte; }
return std.Io.Dir.cwd().readFileAlloc(ctx2.iozz, path, ctx2.allo, .limited(maxz)) catch |err3| { if (err3 == error.StreamTooLong) return error.TooBig; return error.BadInpt; }; }
fn doClean(ctx2: *ctx3.Ctxz) !pipe.Resu { const dict = try ctx3.dictGet(ctx2); return pipe.cleaRun(ctx2.allo, ctx2.conf, dict, try readSrc(ctx2)); }
pub fn runzClea(ctx2: *ctx3.Ctxz) !u8 { const resu = try doClean(ctx2); const resp: Resp = .{ .text = resu.text, .changed = resu.changed, .steps = resu.steps }; try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, resp, resu.text)); return 0; }
pub fn runzChek(ctx2: *ctx3.Ctxz) !u8 { const resu = try doClean(ctx2); const stp = resu.steps; const resp: Resp = .{ .text = resu.text, .changed = resu.changed, .steps = stp }; const plai = if (!resu.changed) try ctx2.allo.dupe(u8, "clean") else try std.fmt.allocPrint(ctx2.allo, "needs cleaning | bad {d} mojb {d} char {d} comp {d} tone {d} stre {d} punc {d} teen {d} spac {d}", .{ stp.bad, stp.mojb, stp.char, stp.comp, stp.tone, stp.stre, stp.punc, stp.teen, stp.spac }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, resp, plai)); return if (resu.changed) 3 else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
