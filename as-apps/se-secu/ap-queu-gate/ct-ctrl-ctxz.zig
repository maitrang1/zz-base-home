// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared command context: config, data dir, output, raw action input, ledger load
// Flo: find config beside exe > load > expand ~ in the data dir > read the raw action from a file or stdin (capped) > load and fold the ledger > print lines to stdout
// I/O: process Init + Args (main) > Ctxz; text out on stdout
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const cfgz = @import("cf-conf-load.zig"); const targ = @import("ct-ctrl-args.zig"); const pexp = @import("ut-path-expa.zig"); const erro = @import("er-erro-type.zig"); const core = @import("ru-queu-core.zig"); const file = @import("st-queu-file.zig");
const CF = .{ .file = "aa-conf-main.json", .cand = [_][]const u8{ "..", "../..", "." }, .stdi = "-" };
pub const VERS = "0.1.0";
pub const Ctxz = struct { init: std.process.Init, allo: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, args: targ.Args, dirz: []const u8, home: []const u8, runz: []const u8, sink: ?*std.ArrayList(u8) = null };
pub const Ledg = struct { rows: []const core.Row, items: []core.Item };
pub fn confFind(allo: std.mem.Allocator, iozz: std.Io, args: targ.Args) !cfgz.Conf { if (args.conf.len > 0) { _ = std.Io.Dir.cwd().statFile(iozz, args.conf, .{}) catch { logz.logz("conf", .erro, "config file not found", args.conf, "check the --conf path"); return error.BadConfig; }; return cfgz.confLoad(allo, iozz, args.conf); } const dirz = std.process.executableDirPathAlloc(iozz, allo) catch "."; for (CF.cand) |rela| { const path = std.fs.path.join(allo, &.{ dirz, rela, CF.file }) catch continue; _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch continue; return cfgz.confLoad(allo, iozz, path); } return .{}; }
pub fn ctxzMake(init: std.process.Init, args: targ.Args) !Ctxz { const allo = init.arena.allocator(); const conf = try confFind(allo, init.io, args); const home = init.environ_map.get("USERPROFILE") orelse init.environ_map.get("HOME") orelse ""; const dirz = pexp.pathExpa(allo, home, cfgz.dataDirz(conf)) catch return error.BadConfig; return .{ .init = init, .allo = allo, .iozz = init.io, .conf = conf, .args = args, .dirz = dirz, .home = home, .runz = try allo.dupe(u8, logz.traceId()) }; }
pub fn outz(ctx2: *const Ctxz, text: []const u8) !void { const line = try std.fmt.allocPrint(ctx2.allo, "{s}\n", .{text}); if (ctx2.sink) |sink| { try sink.appendSlice(ctx2.allo, line); return; } try std.Io.File.stdout().writeStreamingAll(ctx2.iozz, line); }
pub fn nowzMill(ctx2: *const Ctxz) i64 { return @intCast(std.Io.Clock.real.now(ctx2.iozz).toMilliseconds()); }
pub fn takeMill(ctx2: *const Ctxz) i64 { return @as(i64, ctx2.conf.take_secs_maxz) * 1000; }
pub fn jsonOrzz(ctx2: *const Ctxz, valu: anytype, plai: []const u8) ![]const u8 { if (ctx2.args.json) return std.json.Stringify.valueAlloc(ctx2.allo, valu, .{}); return plai; }
pub fn need(opt: ?[]const u8, flag: []const u8) ![]const u8 { return opt orelse erro.usag("missing flag", flag); }
pub fn ledgGet(ctx2: *const Ctxz) !Ledg { const rows = try core.rowsAll(ctx2.allo, try file.ledgRead(ctx2.allo, ctx2.iozz, ctx2.dirz, ctx2.conf.ledg_byte_maxz)); return .{ .rows = rows, .items = try core.itemsOf(ctx2.allo, rows) }; }
pub fn bodyRead(ctx2: *const Ctxz) ![]const u8 { const capz: usize = @as(usize, ctx2.conf.body_byte_maxz) + 1; const path = try need(ctx2.args.file, "--file <path> or --file -"); var byte: []const u8 = undefined; if (std.mem.eql(u8, path, CF.stdi)) { var buff: [4096]u8 = undefined; var rdr = std.Io.File.stdin().readerStreaming(ctx2.iozz, &buff); byte = rdr.interface.allocRemaining(ctx2.allo, .limited(capz)) catch |err3| { if (err3 == error.StreamTooLong) return error.TooBig; return error.BadBody; }; } else { byte = std.Io.Dir.cwd().readFileAlloc(ctx2.iozz, path, ctx2.allo, .limited(capz)) catch |err3| { if (err3 == error.StreamTooLong) return error.TooBig; return error.BadBody; }; } if (byte.len > ctx2.conf.body_byte_maxz) return error.TooBig; if (byte.len == 0) return error.BadBody; return byte; }
pub fn idGet(ctx2: *const Ctxz) ![]const u8 { const idzz = try need(ctx2.args.idzz, "--id"); if (!core.idOkay(idzz)) return erro.usag("bad id (ap- + 12 hex)", idzz); return idzz; }
pub fn nameGet(opt: ?[]const u8, flag: []const u8) ![]const u8 { const name = try need(opt, flag); if (!cfgz.nameOkay(name)) return erro.usag("bad name (a-z 0-9 _ -, max 40) after", flag); return name; }
pub fn noteGet(ctx2: *const Ctxz) ![]const u8 { const note = ctx2.args.note orelse return ""; if (!cfgz.textOkay(note, 200)) return erro.usag("bad --note (max 200 bytes, no control characters)", "--note"); return note; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
