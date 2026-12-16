// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Parse the command line
// Flo: scan argv > flags with values > one command word > usage error on anything else
// I/O: argv (caller) > Args, or BadUsage
// ===================================================================
const std = @import("std");
pub const Args = struct { cmdz: []const u8 = "", ters: bool = false, conf: []const u8 = "", part: []const u8 = "", text: []const u8 = "", medi: []const []const u8 = &.{}, tags: []const []const u8 = &.{}, to: []const u8 = "", code: []const u8 = "", pool: []const u8 = "", stran: bool = false, again: bool = false, tryz: bool = false, probe: bool = false, live: bool = false, dryz: bool = false, json: bool = false, helz: bool = false };
fn split(allo: std.mem.Allocator, lisz: *std.ArrayList([]const u8), valu: []const u8) !void { var iter = std.mem.splitScalar(u8, valu, ','); while (iter.next()) |item| { const word = std.mem.trim(u8, item, " "); if (word.len > 0) try lisz.append(allo, word); } }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { indx.* += 1; if (indx.* >= argv.len or argv[indx.*].len == 0 or std.mem.startsWith(u8, argv[indx.*], "--")) return error.BadUsage; return argv[indx.*]; }
pub fn argsRead(allo: std.mem.Allocator, argv: []const []const u8) !Args { var args: Args = .{}; var medi: std.ArrayList([]const u8) = .empty; var tags: std.ArrayList([]const u8) = .empty; var indx: usize = 0; const eql = std.mem.eql; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (eql(u8, item, "--live")) { args.live = true; } else if (eql(u8, item, "--dry-run")) { args.dryz = true; } else if (eql(u8, item, "--again")) { args.again = true; } else if (eql(u8, item, "--stranger")) { args.stran = true; } else if (eql(u8, item, "--try")) { args.tryz = true; } else if (eql(u8, item, "--probe")) { args.probe = true; } else if (eql(u8, item, "--json")) { args.json = true; } else if (eql(u8, item, "--logs-ters")) { args.ters = true; } else if (eql(u8, item, "--help") or eql(u8, item, "-h")) { args.helz = true; }
else if (eql(u8, item, "--conf")) { args.conf = try takz(argv, &indx); } else if (eql(u8, item, "--part")) { args.part = try takz(argv, &indx); } else if (eql(u8, item, "--code")) { args.code = try takz(argv, &indx); } else if (eql(u8, item, "--pool")) { args.pool = try takz(argv, &indx); } else if (eql(u8, item, "--to")){ args.to = try takz(argv, &indx); } else if (eql(u8, item, "--text")) { args.text = try takz(argv, &indx); } else if (eql(u8, item, "--medi")) { try split(allo, &medi, try takz(argv, &indx)); } else if (eql(u8, item, "--tags")) { try split(allo, &tags, try takz(argv, &indx)); }
else if (item.len == 0 or item[0] == '-' or args.cmdz.len > 0) { return error.BadUsage; } else args.cmdz = item; }
if (args.live and args.dryz) return error.BadUsage; args.medi = medi.items; args.tags = tags.items; return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
