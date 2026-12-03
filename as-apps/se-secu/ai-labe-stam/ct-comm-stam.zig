// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stam and chek commands: label a text, or check it carries the label
// Flo: read text > stam: build stamped text, log a row only with --live > chek: report labeled or not (exit 3 when not)
// I/O: Ctxz with --chan --kind [--lang] [--ai] and --text or --file (caller) > stamped text or verdict on stdout, exit code
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const erro = @import("er-erro-type.zig"); const stam = @import("ru-labl-stam.zig"); const audi = @import("st-stam-audi.zig"); const lock = @import("ru-lock-main.zig");
const Docz = struct { act: []const u8, chan: []const u8, kind: []const u8, lang: []const u8, labl: []const u8, chars: u64, limi_char: u32, logged: bool, text: []const u8 };
const Chkd = struct { labeled: bool, chan: []const u8, kind: []const u8 };
fn reqMake(ctx2: *ctx3.Ctxz) !stam.Req { const chan = ctx2.args.chan orelse return erro.usag("missing flag", "--chan"); const kind = ctx2.args.kind orelse return erro.usag("missing flag", "--kind"); return .{ .chan = chan, .kind = kind, .lang = ctx2.args.lang, .ai = ctx2.args.aiii, .text = try ctx3.textRead(ctx2) }; }
pub fn runzStam(ctx2: *ctx3.Ctxz) !u8 { const req = try reqMake(ctx2); const outz = try stam.stamp(ctx2.allo, ctx2.conf, req); var logd = false; if (ctx2.args.live) { var lokz = try lock.take(ctx2.allo, ctx2.iozz, ctx2.dirz); defer lokz.release(); const mill = ctx3.nowzMill(ctx2); const line = try audi.rowzMake(ctx2.allo, mill, ctx2.runz, outz); try audi.appendRow(ctx2.allo, ctx2.iozz, ctx2.dirz, ctx2.conf.audi_byte_maxz, mill, line); logd = true; } const docz: Docz = .{ .act = @tagName(outz.act), .chan = outz.chan, .kind = outz.kind, .lang = outz.lang, .labl = outz.labl, .chars = outz.chars, .limi_char = outz.limi, .logged = logd, .text = outz.text }; try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, docz, outz.text)); return 0; }
pub fn runzChek(ctx2: *ctx3.Ctxz) !u8 { const req = try reqMake(ctx2); const have = try stam.chek(ctx2.conf, req); const docz: Chkd = .{ .labeled = have, .chan = req.chan, .kind = req.kind }; try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, docz, if (have) "labeled" else "no label")); return if (have) 0 else 3; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
