// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command-line parsing for pl-chat-link
// Flo: walk argv > flags with values > switches > first word = command > typed BadUsage on anything unknown
// I/O: argv strings (caller) > Args struct (slices into argv)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
pub const Args = struct { cmdz: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, conf: []const u8 = "", evid: ?[]const u8 = null, kind: ?[]const u8 = null, ordr: ?[]const u8 = null, chan: ?[]const u8 = null, cidz: ?[]const u8 = null, desc: ?[]const u8 = null, urlz: ?[]const u8 = null, file: ?[]const u8 = null, stat: ?[]const u8 = null, amnt: ?i64 = null, code: ?i64 = null, expi: ?i64 = null, atzz: ?i64 = null, afte: i64 = 0, limz: ?u32 = null };
const VALS = [_]struct { flag: []const u8, fild: []const u8 }{ .{ .flag = "--evid", .fild = "evid" }, .{ .flag = "--kind", .fild = "kind" }, .{ .flag = "--ord", .fild = "ordr" }, .{ .flag = "--chan", .fild = "chan" }, .{ .flag = "--cid", .fild = "cidz" }, .{ .flag = "--desc", .fild = "desc" }, .{ .flag = "--url", .fild = "urlz" }, .{ .flag = "--file", .fild = "file" }, .{ .flag = "--stat", .fild = "stat" } };
const NUMS = [_]struct { flag: []const u8, fild: []const u8 }{ .{ .flag = "--amnt", .fild = "amnt" }, .{ .flag = "--code", .fild = "code" }, .{ .flag = "--expi", .fild = "expi" }, .{ .flag = "--at", .fild = "atzz" } };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: pl-chat-link help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
fn wholNum(comptime Typz: type, text: []const u8, flag: []const u8) !Typz { return std.fmt.parseInt(Typz, text, 10) catch return badz("not a whole number for", flag); }
fn valzSet(args: *Args, argv: []const []const u8, indx: *usize) !bool { const item = argv[indx.*]; inline for (VALS) |pair| { if (std.mem.eql(u8, item, pair.flag)) { if (@field(args, pair.fild) != null) return badz("flag given twice", item); @field(args, pair.fild) = try takz(argv, indx); return true; } } inline for (NUMS) |pair| { if (std.mem.eql(u8, item, pair.flag)) { if (@field(args, pair.fild) != null) return badz("flag given twice", item); const valu = try wholNum(i64, try takz(argv, indx), item); if (valu < 0) return badz("negative number for", item); @field(args, pair.fild) = valu; return true; } } return false; }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
if (std.mem.eql(u8, item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (try valzSet(&args, argv, &indx)) continue;
if (std.mem.eql(u8, item, "--after")) { args.afte = try wholNum(i64, try takz(argv, &indx), item); continue; } if (std.mem.eql(u8, item, "--limit")) { args.limz = try wholNum(u32, try takz(argv, &indx), item); continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; } else return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
