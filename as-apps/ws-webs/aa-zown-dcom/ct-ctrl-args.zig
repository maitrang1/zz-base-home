// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command-line parsing for aa-zown-dcom
// Flo: walk argv > flags with values > switches > first word = command > typed BadUsage on anything unknown
// I/O: argv strings + allocator (caller) > Args struct (slices into argv)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
pub const Args = struct { cmdz: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, core: bool = false, conf: []const u8 = "", outz: []const u8 = "", datz: []const u8 = "", slug: []const u8 = "", lang: []const u8 = "", acti: []const u8 = "", titl: []const u8 = "", port: u16 = 4100, maxr: u32 = 0 };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: aa-zown-dcom help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--core")) { args.core = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
if (std.mem.eql(u8, item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--out")) { args.outz = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--date")) { args.datz = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--slug")) { args.slug = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--lang")) { args.lang = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--title")) { args.titl = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--port")) { const valz = try takz(argv, &indx); args.port = std.fmt.parseInt(u16, valz, 10) catch return badz("bad port", valz); continue; } if (std.mem.eql(u8, item, "--max-req")) { const valz = try takz(argv, &indx); args.maxr = std.fmt.parseInt(u32, valz, 10) catch return badz("bad count", valz); continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; } else if (args.acti.len == 0) { args.acti = item; } else return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
