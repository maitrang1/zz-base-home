// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command-line parsing: command word, flags, the product code for settle
// Flo: argv words > flags with values > Args; BadUsage with a log line
// I/O: argv (no exe) > Args
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 1000, .codm = 64 };
pub const STAT = [_][]const u8{ "pend", "sent", "fail", "skip" };
pub const Args = struct { cmdz: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, conf: []const u8 = "", nich: []const u8 = "", chan: []const u8 = "", stat: []const u8 = "", code: []const u8 = "", maxz: ?u32 = null };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: pp-post-send help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
pub fn statOk(text: []const u8) bool { for (STAT) |one| { if (std.mem.eql(u8, one, text)) return true; } return false; }
fn chanOk(text: []const u8) bool { if (text.len != 4) return false; for (text) |chr| { if (!std.ascii.isLower(chr)) return false; } return true; }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
if (std.mem.eql(u8, item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--nich")) { args.nich = try takz(argv, &indx); continue; }
if (std.mem.eql(u8, item, "--chan")) { const text = try takz(argv, &indx); if (!chanOk(text)) return badz("a channel is 4 lowercase letters, e.g. shor", text); args.chan = text; continue; }
if (std.mem.eql(u8, item, "--stat")) { const text = try takz(argv, &indx); if (!statOk(text)) return badz("--stat is pend, sent, fail or skip", text); args.stat = text; continue; }
if (std.mem.eql(u8, item, "--max")) { const text = try takz(argv, &indx); const valu = std.fmt.parseInt(u32, text, 10) catch return badz("--max needs a whole number 1-1000", text); if (valu < 1 or valu > CF.maxz) return badz("--max needs a whole number 1-1000", text); args.maxz = valu; continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; continue; } if (std.mem.eql(u8, args.cmdz, "settle") and args.code.len == 0) { if (item.len > CF.codm) return badz("a product code is up to 64 characters", item); args.code = item; continue; } return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
