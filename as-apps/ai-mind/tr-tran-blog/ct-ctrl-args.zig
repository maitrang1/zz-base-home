// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read command line words and flags into one Args record
// Flo: walk argv > flags > one command word > checks
// I/O: argv slice (no program name) > Args; error.BadUsage with a log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
pub const Args = struct { cmdz: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, skip: bool = false, conf: []const u8 = "", slug: []const u8 = "", lang: []const u8 = "", site: []const u8 = "", limt: u32 = 0 };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: tr-tran-blog help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--skip-have")) { args.skip = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
if (std.mem.eql(u8, item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--slug")) { args.slug = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--lang")) { args.lang = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--site")) { args.site = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--limit")) { const valz = try takz(argv, &indx); args.limt = std.fmt.parseInt(u32, valz, 10) catch return badz("--limit needs a number", valz); if (args.limt == 0) return badz("--limit must be 1 or more", valz); continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; } else return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
