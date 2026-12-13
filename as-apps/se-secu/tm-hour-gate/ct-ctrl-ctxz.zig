// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared command context: config, data dir, output, ledger load
// Flo: find config beside exe > load > expand ~ in the data dir > load the ledger rows > print lines to stdout
// I/O: process Init + Args (main) > Ctxz; text out on stdout
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const cfgz = @import("cf-conf-load.zig"); const targ = @import("ct-ctrl-args.zig"); const pexp = @import("ut-path-expa.zig"); const erro = @import("er-erro-type.zig"); const core = @import("ru-hour-core.zig"); const file = @import("st-hour-file.zig");
const CF = .{ .file = "aa-conf-main.json", .cand = [_][]const u8{ "..", "../..", "." } };
pub const VERS = "0.1.0";
pub const Ctxz = struct { init: std.process.Init, allo: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, args: targ.Args, dirz: []const u8, home: []const u8, runz: []const u8, sink: ?*std.ArrayList(u8) = null };
// the installed copy (~/.zz-base-bins) has no config beside it: it looks in the repo app folder instead
fn homeDirz(allo: std.mem.Allocator, dirz: []const u8) []const u8 { if (!std.mem.eql(u8, std.fs.path.basename(dirz), ".zz-base-bins")) return dirz; const home = std.fs.path.dirname(dirz) orelse return dirz; const repo = if (@import("builtin").os.tag == .windows) "E:/zz-base-home" else std.fs.path.join(allo, &.{ home, "zz-base-home" }) catch return dirz; return std.fs.path.join(allo, &.{ repo, "as-apps/se-secu/tm-hour-gate" }) catch dirz; }
pub fn confFind(allo: std.mem.Allocator, iozz: std.Io, args: targ.Args) !cfgz.Conf { if (args.conf.len > 0) { _ = std.Io.Dir.cwd().statFile(iozz, args.conf, .{}) catch { logz.logz("conf", .erro, "config file not found", args.conf, "check the --conf path"); return error.BadConfig; }; return cfgz.confLoad(allo, iozz, args.conf); } const dirz = homeDirz(allo, std.process.executableDirPathAlloc(iozz, allo) catch "."); for (CF.cand) |rela| { const path = std.fs.path.join(allo, &.{ dirz, rela, CF.file }) catch continue; _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch continue; return cfgz.confLoad(allo, iozz, path); } return .{}; }
pub fn ctxzMake(init: std.process.Init, args: targ.Args) !Ctxz { const allo = init.arena.allocator(); const conf = try confFind(allo, init.io, args); const home = init.environ_map.get("USERPROFILE") orelse init.environ_map.get("HOME") orelse ""; const dirz = pexp.pathExpa(allo, home, cfgz.dataDirz(conf)) catch return error.BadConfig; return .{ .init = init, .allo = allo, .iozz = init.io, .conf = conf, .args = args, .dirz = dirz, .home = home, .runz = try allo.dupe(u8, logz.traceId()) }; }
pub fn outz(ctx2: *const Ctxz, text: []const u8) !void { const line = try std.fmt.allocPrint(ctx2.allo, "{s}\n", .{text}); if (ctx2.sink) |sink| { try sink.appendSlice(ctx2.allo, line); return; } try std.Io.File.stdout().writeStreamingAll(ctx2.iozz, line); }
pub fn nowzMill(ctx2: *const Ctxz) i64 { if (ctx2.args.now) |fixd| return fixd; return @intCast(std.Io.Clock.real.now(ctx2.iozz).toMilliseconds()); }
pub fn jsonOrzz(ctx2: *const Ctxz, valu: anytype, plai: []const u8) ![]const u8 { if (ctx2.args.json) return std.json.Stringify.valueAlloc(ctx2.allo, valu, .{}); return plai; }
pub fn need(opt: ?[]const u8, flag: []const u8) ![]const u8 { return opt orelse erro.usag("missing flag", flag); }
pub fn contGet(ctx2: *const Ctxz) ![]const u8 { const cont = try need(ctx2.args.cont, "--cont"); if (!cfgz.contOkay(cont)) return erro.usag("bad --cont (1-80 of A-Za-z0-9 _ . : @ + -)", cont); return cont; }
pub fn chanGet(ctx2: *const Ctxz) !cfgz.Chan { const name = try need(ctx2.args.chan, "--chan"); return cfgz.chanFind(ctx2.conf, name) orelse return erro.usag("unknown channel", name); }
pub fn rowsGet(ctx2: *const Ctxz) ![]const core.Row { return core.rowsAll(ctx2.allo, try file.ledgRead(ctx2.allo, ctx2.iozz, ctx2.dirz, ctx2.conf.ledg_byte_maxz)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
