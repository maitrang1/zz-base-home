// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command router: read args > build context > run stat, stag, pack or list
// Flo: argsRead > help/version > ctxzMake > dispatch by command word > exit code
// I/O: process Init > exit code 0-4; errors bubble to ru-main-root
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const erro = @import("er-erro-type.zig"); const stat = @import("ct-comm-stat.zig"); const stag = @import("ct-comm-stag.zig"); const pack = @import("ct-comm-pack.zig"); const list = @import("ct-comm-list.zig");
const CF = .{ .help = "zi-zipp-shar " ++ ctx3.VERS ++ " - stage, pack and list a tool folder as a share zip\n  stat [--json]                            read-only counts of staged folders and zips\n  stag <folder> [--live]                   copy the folder to <data>/share-zip/stage/<name>/ without junk; reports secret-like values\n  pack <folder> [--out f.zip] [--live]     zip a folder to <data>/share-zip/<name>.zip (blocked by findings, exit 3)\n  list <file.zip> [--depth N] [--json]     real contents of a zip, N levels deep (default 4)\nflags: --conf <file> --json --live --dry-run (default) --help\nexit: 0 ok, 1 fail, 2 usage or bad config, 3 findings, 4 another run is active\n" };
fn outz(iozz: std.Io, text: []const u8) void { std.Io.File.stdout().writeStreamingAll(iozz, text) catch {}; }
const Kndz = enum { stat, stag, pack, list, help };
pub fn runzMain(init: std.process.Init) !u8 { const allo = init.arena.allocator(); var itr = try init.minimal.args.iterateAllocator(allo); _ = itr.next(); var argv: std.ArrayList([]const u8) = .empty; while (itr.next()) |arg| try argv.append(allo, arg); const args = try targ.argsRead(argv.items); if (args.helz or args.cmdz.len == 0) { outz(init.io, CF.help); return if (args.helz or args.cmdz.len > 0) 0 else 2; }
const kndz = std.meta.stringToEnum(Kndz, args.cmdz) orelse return erro.usag("unknown command", args.cmdz); if (kndz == .help) { outz(init.io, CF.help); return 0; } if (args.pthz.len > 0 and kndz == .stat) return erro.usag("stat takes no path", args.pthz); if (args.json and (kndz == .stag or kndz == .pack)) return erro.usag("--json works with stat and list only", args.cmdz);
var ctx2 = try ctx3.ctxzMake(init, args); return switch (kndz) { .stat => stat.runzStat(&ctx2), .stag => stag.runzStag(&ctx2), .pack => pack.runzPack(&ctx2), .list => list.runzList(&ctx2), .help => 0 }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
