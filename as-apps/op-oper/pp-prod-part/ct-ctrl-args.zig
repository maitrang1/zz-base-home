// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command-line parsing: command word, product code (show), flags
// Flo: argv words > flags with values > Args; BadUsage with a log line
// I/O: argv (no exe) > Args
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 1000 };
pub const Args = struct { cmdz: []const u8 = "", ters: bool = false, code: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, conf: []const u8 = "", pool: []const u8 = "", nich: []const u8 = "", cate: []const u8 = "", part: []const u8 = "", fold: []const u8 = "", maxz: ?u32 = null };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: pp-prod-part help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--logs-ters")) { args.ters = true; continue; } if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
if (std.mem.eql(u8, item, "--pool")) { args.pool = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--nich")) { args.nich = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--cate")) { args.cate = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--part")) { args.part = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--fold")) { args.fold = try takz(argv, &indx); continue; }
if (std.mem.eql(u8, item, "--max")) { const text = try takz(argv, &indx); const valu = std.fmt.parseInt(u32, text, 10) catch return badz("--max needs a whole number 1-1000", text); if (valu < 1 or valu > CF.maxz) return badz("--max needs a whole number 1-1000", text); args.maxz = valu; continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; continue; } if (std.mem.eql(u8, args.cmdz, "show") and args.code.len == 0) { args.code = item; continue; } return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); if ((args.part.len == 0) != (args.fold.len == 0)) return badz("--part and --fold go", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
