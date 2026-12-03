// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command-line parsing for sn-send-ledg
// Flo: walk argv > flags with values > switches > first word = command > typed BadUsage on anything unknown
// I/O: argv strings (caller) > Args struct (slices into argv)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
pub const Args = struct { cmdz: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, conf: []const u8 = "", idem: ?[]const u8 = null, chan: ?[]const u8 = null, cont: ?[]const u8 = null, purp: ?[]const u8 = null, kind: ?[]const u8 = null, text: ?[]const u8 = null, file: ?[]const u8 = null, asst: ?[]const u8 = null };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: sn-send-ledg help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
if (std.mem.eql(u8, item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--idem")) { args.idem = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--chan")) { args.chan = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--cont")) { args.cont = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--purp")) { args.purp = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--kind")) { args.kind = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--text")) { args.text = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--file")) { args.file = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--as")) { args.asst = try takz(argv, &indx); continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; } else return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); if (args.text != null and args.file != null) return badz("--text and --file cannot be used", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
