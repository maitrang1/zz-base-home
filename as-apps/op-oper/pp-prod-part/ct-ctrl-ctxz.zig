// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Run context: settings (--conf, or aa-conf-main.json beside the exe, or the one in the app folder it was built from), --part/--fold, home folder, output sink, paths
// Flo: --conf file > exe dir candidates (.. ../.. .) > the built-in path > Conf (defaults when none) > home from USERPROFILE / HOME > --part/--fold override (another partner: its own settings file; the pool stays)
// I/O: Args + process init > Ctxz; output to stdout or the JSON sink
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const logz = @import("lo-logz-line.zig"); const cfgz = @import("cf-conf-load.zig"); const targ = @import("ct-ctrl-args.zig"); const dirs = @import("cf-dirs-main.zig");
const CF = .{ .file = "aa-conf-main.json", .cand = [_][]const u8{ "..", "../..", "." } };
// the config of the app folder this exe was built from: an installed copy (on PATH, no config beside it) reads that one
const CONFZ = @import("build_opts").confz;
pub const VERS = "0.9.1";
pub const Ctxz = struct { init: std.process.Init, allo: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, args: targ.Args, home: []const u8, sink: ?*std.ArrayList(u8) = null };
pub fn confFind(allo: std.mem.Allocator, iozz: std.Io, args: targ.Args) !cfgz.Conf { if (args.conf.len > 0) { _ = std.Io.Dir.cwd().statFile(iozz, args.conf, .{}) catch { logz.logz("conf", .erro, "config file not found", args.conf, "check the --conf path"); return error.BadConfig; }; return cfgz.confLoad(allo, iozz, args.conf); } const dirz = std.process.executableDirPathAlloc(iozz, allo) catch "."; for (CF.cand) |rela| { const path = std.fs.path.join(allo, &.{ dirz, rela, CF.file }) catch continue; _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch continue; return cfgz.confLoad(allo, iozz, path); } return cfgz.confLoad(allo, iozz, CONFZ); }
pub fn ctxzMake(init: std.process.Init, args: targ.Args) !Ctxz { const allo = init.arena.allocator(); var conf = try confFind(allo, init.io, args); const main_iden = conf.part_iden; const main_fold = conf.part_fold; if (args.pool.len > 0) try cfgz.poolSet(&conf, args.pool); const home = init.environ_map.get("USERPROFILE") orelse init.environ_map.get("HOME") orelse ""; var own = true; if (args.part.len > 0) { own = std.mem.eql(u8, args.part, main_iden) and std.mem.eql(u8, args.fold, main_fold); conf.part_iden = args.part; conf.part_fold = args.fold; try cfgz.confChek(conf); if (!own) conf = try cfgz.partConf(allo, init.io, conf, try dirs.partFile(allo, conf, builtin.os.tag == .windows, home)); } // only desc reads your partner file, so a slip in it never stops the scheduled runz
if (own and std.mem.eql(u8, args.cmdz, "desc") and cfgz.partReady(conf)) conf = try cfgz.ownConf(allo, init.io, conf, try dirs.partFile(allo, conf, builtin.os.tag == .windows, home));
return .{ .init = init, .allo = allo, .iozz = init.io, .conf = conf, .args = args, .home = home }; }
pub fn dirsGet(ctx2: *const Ctxz, nich: []const u8) !dirs.Dirs { return dirs.dirsOf(ctx2.allo, ctx2.conf, builtin.os.tag == .windows, ctx2.home, nich); }
pub fn outz(ctx2: *const Ctxz, text: []const u8) !void { const line = try std.fmt.allocPrint(ctx2.allo, "{s}{s}", .{ text, if (ctx2.args.ters and ctx2.sink == null) "; " else "\n" }); if (ctx2.sink) |sink| { try sink.appendSlice(ctx2.allo, line); return; } try std.Io.File.stdout().writeStreamingAll(ctx2.iozz, line); }
// --logs-ters: "name field n ..." with the non-zero counts of this run, "name ok" when nothing changed
pub fn terz(ctx2: *const Ctxz, name: []const u8, valu: anytype) ![]const u8 { var outp: std.ArrayList(u8) = .empty; if (!ctx2.args.live) try outp.appendSlice(ctx2.allo, "dry "); try outp.appendSlice(ctx2.allo, name); const base = outp.items.len; inline for (@typeInfo(@TypeOf(valu)).@"struct".field_names) |key| { const numb = @field(valu, key); if (numb != 0) try outp.print(ctx2.allo, " {s} {d}", .{ key, numb }); } if (outp.items.len == base) try outp.appendSlice(ctx2.allo, " ok"); return outp.items; }
pub fn jsonOrzz(ctx2: *const Ctxz, valu: anytype, plai: []const u8) ![]const u8 { if (ctx2.args.json) return std.json.Stringify.valueAlloc(ctx2.allo, valu, .{}); return plai; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
