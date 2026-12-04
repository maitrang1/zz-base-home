// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the command line into one Args struct
// Flo: walk argv > flags with a value take the next item > refuse unknown flags, repeats and clashes
// I/O: argv slice > Args or BadUsage
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
pub const Args = struct { cmdz: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, conf: []const u8 = "", kind: ?[]const u8 = null, from: ?[]const u8 = null, by: ?[]const u8 = null, file: ?[]const u8 = null, note: ?[]const u8 = null, key: ?[]const u8 = null, idzz: ?[]const u8 = null, hash: ?[]const u8 = null, stz: ?[]const u8 = null, after: u64 = 0, limz: u32 = 100 };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: ap-queu-gate help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
fn numz(argv: []const []const u8, indx: *usize, comptime Typz: type) !Typz { const nowz = argv[indx.*]; const text = try takz(argv, indx); return std.fmt.parseInt(Typz, text, 10) catch return badz("not a number after", nowz); }
fn slot(args: *Args, flag: []const u8) ?*?[]const u8 { if (std.mem.eql(u8, flag, "--kind")) return &args.kind; if (std.mem.eql(u8, flag, "--from")) return &args.from; if (std.mem.eql(u8, flag, "--by")) return &args.by; if (std.mem.eql(u8, flag, "--file")) return &args.file; if (std.mem.eql(u8, flag, "--note")) return &args.note; if (std.mem.eql(u8, flag, "--key")) return &args.key; if (std.mem.eql(u8, flag, "--id")) return &args.idzz; if (std.mem.eql(u8, flag, "--hash")) return &args.hash; if (std.mem.eql(u8, flag, "--st")) return &args.stz; return null; }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
if (std.mem.eql(u8, item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--after")) { args.after = try numz(argv, &indx, u64); continue; } if (std.mem.eql(u8, item, "--limit")) { args.limz = try numz(argv, &indx, u32); continue; }
if (slot(&args, item)) |dest| { if (dest.* != null) return badz("flag given twice", item); dest.* = try takz(argv, &indx); continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; } else return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
