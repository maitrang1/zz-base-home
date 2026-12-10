// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command serve: show the built site on http://127.0.0.1:<port>/ for a local look
// Flo: check out folder > bind loopback port > print the address > serve until stopped (Ctrl-C) or --max-req connections
// I/O: Ctxz (caller) > HTTP on 127.0.0.1 only; reads the out folder, writes nothing; exit 0 ok, 4 port busy
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const serv = @import("ru-site-serv.zig"); const fwri = @import("st-file-writ.zig"); const erro = @import("er-erro-type.zig");
pub fn runzServe(ctx2: *ctx3.Ctxz) !u8 { if (ctx2.sink != null) return erro.usag("serve has no --json", "--json"); if (!fwri.fileHave(ctx2.iozz, try std.fs.path.join(ctx2.allo, &.{ ctx2.outz, "index.html" }))) { logz.logz("serve", .erro, "out folder is not a built site", ctx2.outz, "run: zz-zown-dcom build --live first"); return 1; }
var srv = serv.bind(ctx2.iozz, ctx2.args.port) catch |err3| { logz.logz("serve", .erro, "cannot listen", @errorName(err3), "pick another port with --port"); return error.PortBusy; }; defer srv.deinit(ctx2.iozz);
try ctx3.outLin(ctx2, try std.fmt.allocPrint(ctx2.allo, "serving http://127.0.0.1:{d}/ from {s} (Ctrl-C to stop)", .{ serv.portOf(&srv), ctx2.outz })); serv.loop(ctx2.iozz, &srv, ctx2.outz, ctx2.args.maxr) catch |err3| { logz.logz("serve", .erro, "server stopped", @errorName(err3), "run it again"); return error.PortBusy; }; try ctx3.outLin(ctx2, "serve: done"); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
