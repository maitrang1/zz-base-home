// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command-line parsing for vi-text-clea
// Flo: walk argv > flags with values > switches > first word = command > typed BadUsage on anything unknown
// I/O: argv strings + allocator (caller) > Args struct (slices into argv)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const nch = @import("cf-nich-load.zig");
pub const Args = struct { cmdz: []const u8 = "", ters: bool = false, json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, nich: []const u8 = "", gatz: bool = false, conf: []const u8 = "", pool: []const u8 = "", text: ?[]const u8 = null, inpf: ?[]const u8 = null, outf: ?[]const u8 = null };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: vi-text-clea help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
pub fn argsRead(allo: std.mem.Allocator, argv: []const []const u8) !Args { _ = allo; var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--logs-ters")) { args.ters = true; continue; } if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--gate")) { args.gatz = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
if (std.mem.eql(u8, item, "--pool")) { args.pool = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--text")) { args.text = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--in")) { args.inpf = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--out")) { args.outf = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--nich")) { args.nich = try takz(argv, &indx); if (!nch.idOk(args.nich)) return badz("--nich needs 4 lowercase letters", args.nich); continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; } else return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
