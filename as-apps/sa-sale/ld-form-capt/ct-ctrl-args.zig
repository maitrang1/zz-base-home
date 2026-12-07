// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command-line parsing for ld-form-capt
// Flo: walk argv > flags with values > switches > first word = command > typed BadUsage on anything unknown
// I/O: argv strings (caller) > Args struct (slices into argv)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
pub const Args = struct { cmdz: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, conf: []const u8 = "", evid: ?[]const u8 = null, srcz: ?[]const u8 = null, tagz: ?[]const u8 = null, name: ?[]const u8 = null, phon: ?[]const u8 = null, mail: ?[]const u8 = null, cidz: ?[]const u8 = null, purp: ?[]const u8 = null, word: ?[]const u8 = null, leid: ?[]const u8 = null, file: ?[]const u8 = null, atzz: ?i64 = null, afte: i64 = 0, limz: ?u32 = null };
const VALS = [_]struct { flag: []const u8, fild: []const u8 }{ .{ .flag = "--evid", .fild = "evid" }, .{ .flag = "--src", .fild = "srcz" }, .{ .flag = "--tag", .fild = "tagz" }, .{ .flag = "--name", .fild = "name" }, .{ .flag = "--phon", .fild = "phon" }, .{ .flag = "--mail", .fild = "mail" }, .{ .flag = "--cid", .fild = "cidz" }, .{ .flag = "--purp", .fild = "purp" }, .{ .flag = "--word", .fild = "word" }, .{ .flag = "--lead", .fild = "leid" }, .{ .flag = "--file", .fild = "file" } };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: ld-form-capt help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
fn wholNum(comptime Typz: type, text: []const u8, flag: []const u8) !Typz { return std.fmt.parseInt(Typz, text, 10) catch return badz("not a whole number for", flag); }
fn mill(text: []const u8, flag: []const u8) !i64 { const valu = try wholNum(i64, text, flag); if (valu < 0) return badz("negative time for", flag); return valu; }
fn valzSet(args: *Args, argv: []const []const u8, indx: *usize) !bool { const item = argv[indx.*]; inline for (VALS) |pair| { if (std.mem.eql(u8, item, pair.flag)) { if (@field(args, pair.fild) != null) return badz("flag given twice", item); @field(args, pair.fild) = try takz(argv, indx); return true; } } return false; }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
if (std.mem.eql(u8, item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (try valzSet(&args, argv, &indx)) continue;
if (std.mem.eql(u8, item, "--at")) { args.atzz = try mill(try takz(argv, &indx), item); continue; } if (std.mem.eql(u8, item, "--after")) { args.afte = try wholNum(i64, try takz(argv, &indx), item); continue; } if (std.mem.eql(u8, item, "--limit")) { args.limz = try wholNum(u32, try takz(argv, &indx), item); continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; } else return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
