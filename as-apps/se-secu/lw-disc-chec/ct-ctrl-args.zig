// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command-line parsing for lw-disc-chec
// Flo: walk argv > flags with values > switches > first word = command > typed BadUsage on anything unknown
// I/O: argv strings (caller) > Args struct (slices into argv)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
pub const Args = struct { cmdz: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, labl: bool = false, conf: []const u8 = "", text: ?[]const u8 = null, file: ?[]const u8 = null, camp: []const u8 = "", kocz: []const u8 = "", post: []const u8 = "", plat: []const u8 = "", date: []const u8 = "", after: u64 = 0, limz: usize = 100 };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: lw-disc-chec help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
fn numz(argv: []const []const u8, indx: *usize) !u64 { const text = try takz(argv, indx); return std.fmt.parseInt(u64, text, 10) catch badz("not a number", text); }
const Valz = struct { flag: []const u8, name: []const u8 };
const VALZ = [_]Valz{ .{ .flag = "--conf", .name = "conf" }, .{ .flag = "--camp", .name = "camp" }, .{ .flag = "--kocz", .name = "kocz" }, .{ .flag = "--post", .name = "post" }, .{ .flag = "--plat", .name = "plat" }, .{ .flag = "--date", .name = "date" } };
fn valzSet(args: *Args, item: []const u8, argv: []const []const u8, indx: *usize) !bool { inline for (VALZ) |valz| { if (std.mem.eql(u8, item, valz.flag)) { @field(args, valz.name) = try takz(argv, indx); return true; } } return false; }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--labl")) { args.labl = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
if (try valzSet(&args, item, argv, &indx)) continue; if (std.mem.eql(u8, item, "--text")) { args.text = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--file")) { args.file = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--after")) { args.after = try numz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--limit")) { args.limz = @intCast(try numz(argv, &indx)); continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; } else return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); if (args.text != null and args.file != null) return badz("--text and --file cannot be used", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
