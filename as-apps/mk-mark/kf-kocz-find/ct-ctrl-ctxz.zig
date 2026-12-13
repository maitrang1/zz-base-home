// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared command context: config, data dir, output, db handles, brief pick, transaction end
// Flo: find config beside exe > load > expand ~ in data dir > open the db on demand (read / live / dry) > print lines to stdout
// I/O: process Init + Args (main) > Ctxz; text out on stdout
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const cfgz = @import("cf-conf-load.zig"); const targ = @import("ct-ctrl-args.zig"); const pexp = @import("ut-path-expa.zig"); const sqli = @import("st-find-sqli.zig"); const sche = @import("st-find-sche.zig"); const bsto = @import("st-find-brie.zig"); const erro = @import("er-erro-type.zig"); const vali = @import("ru-cand-vali.zig"); const lock = @import("ru-lock-main.zig");
const CF = .{ .file = "aa-conf-main.json", .cand = [_][]const u8{ "..", "../..", "." } };
pub const VERS = "0.1.0";
pub const How = enum { read, live, dry };
pub const Ctxz = struct { init: std.process.Init, allo: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, args: targ.Args, dirz: []const u8, home: []const u8, sink: ?*std.ArrayList(u8) = null };
pub const Pair = struct { plat: []const u8, hand: []const u8 };
// the installed copy (~/.zz-base-bins) has no config beside it: it looks in the repo app folder instead
fn homeDirz(allo: std.mem.Allocator, dirz: []const u8) []const u8 { if (!std.mem.eql(u8, std.fs.path.basename(dirz), ".zz-base-bins")) return dirz; const home = std.fs.path.dirname(dirz) orelse return dirz; const repo = if (@import("builtin").os.tag == .windows) "E:/zz-base-home" else std.fs.path.join(allo, &.{ home, "zz-base-home" }) catch return dirz; return std.fs.path.join(allo, &.{ repo, "as-apps/mk-mark/kf-kocz-find" }) catch dirz; }
pub fn confFind(allo: std.mem.Allocator, iozz: std.Io, args: targ.Args) !cfgz.Conf { if (args.conf.len > 0) { _ = std.Io.Dir.cwd().statFile(iozz, args.conf, .{}) catch { logz.logz("conf", .erro, "config file not found", args.conf, "check the --conf path"); return error.BadConfig; }; return cfgz.confLoad(allo, iozz, args.conf); } const dirz = homeDirz(allo, std.process.executableDirPathAlloc(iozz, allo) catch "."); for (CF.cand) |rela| { const path = std.fs.path.join(allo, &.{ dirz, rela, CF.file }) catch continue; _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch continue; return cfgz.confLoad(allo, iozz, path); } return .{}; }
pub fn ctxzMake(init: std.process.Init, args: targ.Args) !Ctxz { const allo = init.arena.allocator(); const conf = try confFind(allo, init.io, args); const home = init.environ_map.get("USERPROFILE") orelse init.environ_map.get("HOME") orelse ""; const dirz = pexp.pathExpa(allo, home, cfgz.dataDirz(conf)) catch return error.BadConfig; return .{ .init = init, .allo = allo, .iozz = init.io, .conf = conf, .args = args, .dirz = dirz, .home = home }; }
pub fn outz(ctx2: *const Ctxz, text: []const u8) !void { const line = try std.fmt.allocPrint(ctx2.allo, "{s}\n", .{text}); if (ctx2.sink) |sink| { try sink.appendSlice(ctx2.allo, line); return; } try std.Io.File.stdout().writeStreamingAll(ctx2.iozz, line); }
pub fn nowzMill(ctx2: *const Ctxz) i64 { return @intCast(std.Io.Clock.real.now(ctx2.iozz).toMilliseconds()); }
pub fn dbPath(ctx2: *const Ctxz) ![:0]u8 { const full = try std.fs.path.join(ctx2.allo, &.{ ctx2.dirz, sche.CF.dbfn }); return ctx2.allo.dupeSentinel(u8, full, 0); }
pub fn dbHave(ctx2: *const Ctxz) bool { const path = dbPath(ctx2) catch return false; _ = std.Io.Dir.cwd().statFile(ctx2.iozz, path, .{}) catch return false; return true; }
pub fn dbOpen(ctx2: *const Ctxz, how: How) !sqli.Dbzz { if (how == .read) return sche.findOpen(ctx2.allo, try dbPath(ctx2), true, ctx2.conf); if (how == .dry and !dbHave(ctx2)) return sche.memoOpen(ctx2.allo, ctx2.conf); try std.Io.Dir.cwd().createDirPath(ctx2.iozz, ctx2.dirz); return sche.findOpen(ctx2.allo, try dbPath(ctx2), false, ctx2.conf); }
pub fn readOpen(ctx2: *const Ctxz) !sqli.Dbzz { if (!dbHave(ctx2)) { logz.logz("data", .erro, "no data yet", ctx2.dirz, "import creators first: kf-kocz-find impo <file>"); return error.NotFound; } return dbOpen(ctx2, .read); }
pub fn lockTake(ctx2: *const Ctxz) !?lock.Lock { if (!ctx2.args.live) return null; return try lock.take(ctx2.allo, ctx2.iozz, ctx2.dirz); }
pub fn txnEnd(ctx2: *const Ctxz, dbzz: *sqli.Dbzz) !void { if (ctx2.args.live) try dbzz.comm() else dbzz.roll(); }
pub fn jsonOrzz(ctx2: *const Ctxz, valu: anytype, plai: []const u8) ![]const u8 { if (ctx2.args.json) return std.json.Stringify.valueAlloc(ctx2.allo, valu, .{}); return plai; }
pub fn modeWord(ctx2: *const Ctxz) []const u8 { return if (ctx2.args.live) "live" else "dry-run (add --live to apply)"; }
pub fn briePick(ctx2: *const Ctxz, dbzz: *sqli.Dbzz) ![]const u8 { if (ctx2.args.brie.len > 0) return ctx2.args.brie; const lis = try bsto.all(dbzz, ctx2.allo); if (lis.len == 1) return lis[0].name; if (lis.len == 0) return error.NoBrie; return erro.usag("several briefs exist, choose one with", "--brief <name>"); }
pub fn pairMake(ctx2: *const Ctxz, text: []const u8) !Pair { const cut = std.mem.indexOfScalar(u8, text, ':') orelse return erro.usag("creator must look like plat:handle, got", text); if (cut == 0 or cut + 1 >= text.len) return erro.usag("creator must look like plat:handle, got", text); return .{ .plat = try vali.platCano(ctx2.conf, text[0..cut]), .hand = try vali.handCano(ctx2.allo, text[cut + 1 ..]) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
