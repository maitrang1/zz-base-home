// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command-line parsing for em-repl-draf
// Flo: walk argv > flags with values > switches > first word = command > typed BadUsage on anything unknown
// I/O: argv strings (caller) > Args struct (slices into argv)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
pub const Args = struct { cmdz: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, conf: []const u8 = "", kind: ?[]const u8 = null, chan: ?[]const u8 = null, cidz: ?[]const u8 = null, evid: ?[]const u8 = null, text: ?[]const u8 = null, star: ?u8 = null, ctxz: ?[]const u8 = null, ownr: ?[]const u8 = null, file: ?[]const u8 = null, atzz: ?i64 = null, afte: i64 = 0, limz: ?u32 = null, days: ?u32 = null };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: em-repl-draf help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
fn wholNum(comptime Typz: type, text: []const u8, flag: []const u8) !Typz { return std.fmt.parseInt(Typz, text, 10) catch return badz("not a whole number for", flag); }
fn mill(text: []const u8, flag: []const u8) !i64 { const valu = try wholNum(i64, text, flag); if (valu < 0) return badz("negative time for", flag); return valu; }
fn flag(item: []const u8, name: []const u8) bool { return std.mem.eql(u8, item, name); }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (flag(item, "--json")) { args.json = true; continue; } if (flag(item, "--live")) { args.live = true; continue; } if (flag(item, "--dry-run")) { args.dryz = true; continue; } if (flag(item, "--help") or flag(item, "-h")) { args.helz = true; continue; }
if (flag(item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (flag(item, "--kind")) { args.kind = try takz(argv, &indx); continue; } if (flag(item, "--chan")) { args.chan = try takz(argv, &indx); continue; } if (flag(item, "--cid")) { args.cidz = try takz(argv, &indx); continue; } if (flag(item, "--evid")) { args.evid = try takz(argv, &indx); continue; } if (flag(item, "--text")) { args.text = try takz(argv, &indx); continue; } if (flag(item, "--ctx")) { args.ctxz = try takz(argv, &indx); continue; } if (flag(item, "--owner")) { args.ownr = try takz(argv, &indx); continue; } if (flag(item, "--file")) { args.file = try takz(argv, &indx); continue; }
if (flag(item, "--star")) { args.star = try wholNum(u8, try takz(argv, &indx), item); continue; } if (flag(item, "--at")) { args.atzz = try mill(try takz(argv, &indx), item); continue; } if (flag(item, "--after")) { args.afte = try wholNum(i64, try takz(argv, &indx), item); continue; } if (flag(item, "--limit")) { args.limz = try wholNum(u32, try takz(argv, &indx), item); continue; } if (flag(item, "--days")) { args.days = try wholNum(u32, try takz(argv, &indx), item); continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; } else return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
