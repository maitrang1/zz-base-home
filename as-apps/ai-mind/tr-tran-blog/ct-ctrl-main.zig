// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command router: read args > build context > run stat, tran or chek
// Flo: argsRead > help > ctxzMake > dispatch by command word > exit code
// I/O: process Init > exit code 0-4; errors bubble to ru-main-root
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const erro = @import("er-erro-type.zig"); const stat = @import("ct-comm-stat.zig"); const tran = @import("ct-comm-tran.zig"); const chek = @import("ct-comm-chek.zig");
const CF = .{ .help = "tr-tran-blog " ++ ctx3.VERS ++ " - translate a blog post into every site language with the local NLLB server\n  stat [--json]                                   server up or down, language and post counts\n  tran --slug s [--lang c] [--limit n] [--skip-have] [--live]   translate source/blogs/<slug>.md into source/blogs-i18n/<lang>/<slug>.md; prints DONE:<lang> per file\n  chek --slug s [--lang c] [--json]               list machine-translation damage per language, exit 3 when found\nflags: --site <folder> --conf <file> --json --live --dry-run (default) --help\nserver: the NLLB server named in aa-conf-main.json (default http://127.0.0.1:8000), see funcs/server.py\nexit: 0 ok, 1 fail, 2 usage or bad config, 3 findings, 4 another run is active\n" };
fn outz(iozz: std.Io, text: []const u8) void { std.Io.File.stdout().writeStreamingAll(iozz, text) catch {}; }
const Kndz = enum { stat, tran, chek, help };
pub fn runzMain(init: std.process.Init) !u8 { const allo = init.arena.allocator(); var itr = try init.minimal.args.iterateAllocator(allo); _ = itr.next(); var argv: std.ArrayList([]const u8) = .empty; while (itr.next()) |arg| try argv.append(allo, arg); const args = try targ.argsRead(argv.items); if (args.helz or args.cmdz.len == 0) { outz(init.io, CF.help); return if (args.helz or args.cmdz.len > 0) 0 else 2; }
const kndz = std.meta.stringToEnum(Kndz, args.cmdz) orelse return erro.usag("unknown command", args.cmdz); if (kndz == .help) { outz(init.io, CF.help); return 0; } if ((kndz == .tran or kndz == .chek) and args.slug.len == 0) return erro.usag("--slug is required for", args.cmdz); if (kndz == .stat and args.slug.len > 0) return erro.usag("stat takes no --slug", args.slug); if (args.json and kndz == .tran) return erro.usag("--json works with stat and chek only", args.cmdz); if (args.skip and kndz != .tran) return erro.usag("--skip-have works with tran only", args.cmdz);
var ctx2 = try ctx3.ctxzMake(init, args); return switch (kndz) { .stat => stat.runzStat(&ctx2), .tran => tran.runzTran(&ctx2), .chek => chek.runzChek(&ctx2), .help => 0 }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
