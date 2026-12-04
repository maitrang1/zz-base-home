// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command-line parsing for ph-prof-phot
// Flo: walk argv > flags with values > switches > first word = command, second = upload key > typed BadUsage on anything unknown
// I/O: argv strings (caller) > Args struct (slices into argv)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
pub const Args = struct { cmdz: []const u8 = "", sele: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, conf: []const u8 = "", only: []const u8 = "", day: []const u8 = "", asaz: []const u8 = "", nowz: ?i64 = null, limz: ?u32 = null };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: ph-prof-phot help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
fn wholNum(comptime Typz: type, text: []const u8, flag: []const u8) !Typz { return std.fmt.parseInt(Typz, text, 10) catch return badz("not a whole number for", flag); }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
if (std.mem.eql(u8, item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--only")) { args.only = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--day")) { args.day = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--as")) { args.asaz = try takz(argv, &indx); continue; }
if (std.mem.eql(u8, item, "--now")) { args.nowz = try wholNum(i64, try takz(argv, &indx), item); continue; } if (std.mem.eql(u8, item, "--limit")) { args.limz = try wholNum(u32, try takz(argv, &indx), item); continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; } else if (args.sele.len == 0) { args.sele = item; } else return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); if (args.live and (args.nowz != null or args.day.len > 0)) return badz("--now and --day are preview-only, not with", "--live"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
