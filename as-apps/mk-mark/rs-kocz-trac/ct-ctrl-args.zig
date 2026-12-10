// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command-line parsing for rs-kocz-trac
// Flo: walk argv > flags with values > switches > first word = command, second = selector > typed BadUsage on anything unknown
// I/O: argv strings (caller) > Args struct (slices into argv)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
pub const Args = struct { cmdz: []const u8 = "", sele: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, conf: []const u8 = "", fmtz: []const u8 = "", plat: []const u8 = "", camp: []const u8 = "", sort: []const u8 = "", from: []const u8 = "", to: []const u8 = "", limz: ?u32 = null, skip: u32 = 0, batc: ?u32 = null };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: rs-kocz-trac help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
fn wholNum(comptime Typz: type, text: []const u8, flag: []const u8) !Typz { return std.fmt.parseInt(Typz, text, 10) catch return badz("not a whole number for", flag); }
const TXT = [_][]const u8{ "--conf", "--format", "--plat", "--camp", "--sort", "--from", "--to" };
fn textSet(args: *Args, flag: []const u8, valu: []const u8) void { if (std.mem.eql(u8, flag, "--conf")) args.conf = valu else if (std.mem.eql(u8, flag, "--format")) args.fmtz = valu else if (std.mem.eql(u8, flag, "--plat")) args.plat = valu else if (std.mem.eql(u8, flag, "--camp")) args.camp = valu else if (std.mem.eql(u8, flag, "--sort")) args.sort = valu else if (std.mem.eql(u8, flag, "--from")) args.from = valu else args.to = valu; }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; outr: while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
for (TXT) |flag| { if (std.mem.eql(u8, item, flag)) { textSet(&args, flag, try takz(argv, &indx)); continue :outr; } }
if (std.mem.eql(u8, item, "--limit")) { args.limz = try wholNum(u32, try takz(argv, &indx), item); continue; } if (std.mem.eql(u8, item, "--skip")) { args.skip = try wholNum(u32, try takz(argv, &indx), item); continue; } if (std.mem.eql(u8, item, "--batch")) { args.batc = try wholNum(u32, try takz(argv, &indx), item); continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; } else if (args.sele.len == 0) { args.sele = item; } else return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
