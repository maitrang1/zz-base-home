// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command-line parsing: command word, flags, settle key
// Flo: argv words > flags with values > Args; BadUsage with a log line
// I/O: argv (no exe) + arena > Args
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 1000, .keym = 16 };
pub const STAT = [_][]const u8{ "pend", "sent", "fail", "skip" };
pub const Args = struct { cmdz: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, conf: []const u8 = "", part: []const u8 = "", text: []const u8 = "", media: []const u8 = "", title: []const u8 = "", price: []const u8 = "", tag: []const u8 = "", url: []const u8 = "", cars: []const u8 = "", code: []const u8 = "", nich: []const u8 = "", rehearse: bool = false, stat: []const u8 = "", keyz: []const u8 = "", maxz: ?u32 = null };
const VALS = [_][]const u8{ "--conf", "--part", "--text", "--title", "--price", "--tag", "--url", "--cars", "--code", "--nich" };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: fb-face-post help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len or argv[indx.*].len == 0) return badz("missing value after", nowz); return argv[indx.*]; }
pub fn statOk(text: []const u8) bool { for (STAT) |one| { if (std.mem.eql(u8, one, text)) return true; } return false; }
pub fn argsRead(allo: std.mem.Allocator, argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--rehearse")) { args.rehearse = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
var done = false; inline for (VALS) |nam| { if (!done and std.mem.eql(u8, item, nam)) { @field(args, nam[2..]) = try takz(argv, &indx); done = true; } } if (done) continue;
if (std.mem.eql(u8, item, "--media")) { const text = try takz(argv, &indx); args.media = if (args.media.len == 0) text else try std.fmt.allocPrint(allo, "{s},{s}", .{ args.media, text }); continue; }
if (std.mem.eql(u8, item, "--stat")) { const text = try takz(argv, &indx); if (!statOk(text)) return badz("--stat is pend, sent, fail or skip", text); args.stat = text; continue; }
if (std.mem.eql(u8, item, "--max")) { const text = try takz(argv, &indx); const valu = std.fmt.parseInt(u32, text, 10) catch return badz("--max needs a whole number 1-1000", text); if (valu < 1 or valu > CF.maxz) return badz("--max needs a whole number 1-1000", text); args.maxz = valu; continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; continue; } if (std.mem.eql(u8, args.cmdz, "settle") and args.keyz.len == 0) { if (item.len > CF.keym) return badz("a key is 16 characters", item); args.keyz = item; continue; } return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); if (args.cars.len > 0 and !std.mem.eql(u8, args.cmdz, "mpla")) return badz("--cars works only with", "mpla"); if (args.rehearse and ((args.cars.len == 0 and !std.mem.eql(u8, args.cmdz, "cars")) or args.live or args.dryz)) return badz("--rehearse needs", "cars or mpla --cars, without --live or --dry-run"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
