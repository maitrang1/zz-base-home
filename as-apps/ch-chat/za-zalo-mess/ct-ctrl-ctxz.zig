// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared command context: config, paths, account pick, store open
// Flo: argv + config file > Ctx (paths made, none for help) > account list or one account > store per account
// I/O: init + Args (caller) > Ctx; account names (config alias list); Stor per account
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const targ = @import("ct-ctrl-args.zig"); const cfgz = @import("cf-conf-load.zig"); const dirz = @import("cf-dirs-main.zig"); const logz = @import("lo-logz-line.zig"); const st = @import("st-mess-data.zig");
const NONE: dirz.Dirs = .{ .root = "", .prof = "", .data = "", .dbzz = "", .lock = "", .stop = "", .cons = "" };
pub const Ctx = struct { init: std.process.Init, allo: std.mem.Allocator, args: targ.Args, cfg: cfgz.Conf, dirs: dirz.Dirs, home: []const u8 };
pub fn say(ctx: Ctx, text: []const u8) void { const line = std.fmt.allocPrint(ctx.allo, "{s}\n", .{text}) catch return; std.Io.File.stdout().writeStreamingAll(ctx.init.io, line) catch {}; }
fn confPath(ctx: std.process.Init, allo: std.mem.Allocator) []const u8 { const dirp = std.process.executableDirPathAlloc(ctx.io, allo) catch return "aa-conf-main.json"; const ups = [_][]const u8{ ".", "..", "../.." }; for (ups) |up| { const pth = std.fs.path.join(allo, &.{ dirp, up, "aa-conf-main.json" }) catch continue; if (std.Io.Dir.cwd().statFile(ctx.io, pth, .{})) |_| return pth else |_| {} } return "aa-conf-main.json"; }
pub fn ctxMake(init: std.process.Init, args: targ.Args) !Ctx { const allo = init.arena.allocator(); var cfg = try cfgz.confOver(allo, init.io, confPath(init, allo), args.conf); if (args.pool.len > 0) try cfgz.poolSet(allo, &cfg, args.pool, args.acct); const home = init.environ_map.get("USERPROFILE") orelse init.environ_map.get("HOME") orelse "."; if (std.mem.eql(u8, args.cmd, "help")) return .{ .init = init, .allo = allo, .args = args, .cfg = cfg, .dirs = NONE, .home = home }; const dirs = try dirz.dirsOf(allo, cfg, builtin.os.tag == .windows, home); try dirz.dirsMake(init.io, dirs); return .{ .init = init, .allo = allo, .args = args, .cfg = cfg, .dirs = dirs, .home = home }; }
pub fn needConsent(ctx: Ctx) !void { if (!dirz.consentOn(ctx.allo, ctx.init.io, ctx.dirs)) return error.NoConsent; }
pub fn jsonOrText(ctx: Ctx, jsonv: []const u8, text: []const u8) void { say(ctx, if (ctx.args.json) jsonv else text); }
fn acctBad(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("acct", .erro, what, toke, "use one alias of acct_list, with --acct <alias>"); return error.BadUsage; }
pub fn acctOf(list: []const []const u8, want: []const u8) ![]const u8 { if (want.len > 0) { for (list) |acct| { if (std.mem.eql(u8, acct, want)) return acct; } return acctBad("unknown account", want); } if (list.len == 1) return list[0]; return acctBad("several accounts", "this command needs --acct"); }
pub fn acctPick(ctx: Ctx) ![]const u8 { return acctOf(ctx.cfg.acct_list, ctx.args.acct); }
pub fn acctAll(ctx: Ctx) ![]const []const u8 { if (ctx.args.acct.len == 0) return ctx.cfg.acct_list; const one = try acctPick(ctx); const out = try ctx.allo.alloc([]const u8, 1); out[0] = one; return out; }
pub fn storOpen(ctx: Ctx, acct: []const u8) !st.Stor { return st.Stor.open(ctx.init.gpa, ctx.dirs.dbzz, acct); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
