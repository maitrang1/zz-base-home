// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command line words > Args: one command, flags in any order; show takes one product code
// Flo: each word > flag (bool or with a value) or command or positional (code) > dry-run + live together = usage error
// I/O: argv (no exe name) > Args; error BadUsage with a log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .maxz = 100000, .codm = 64 };
pub const Args = struct { cmdz: []const u8 = "", ters: bool = false, json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, nich: []const u8 = "", conf: []const u8 = "", pool: []const u8 = "", from: []const u8 = "", code: []const u8 = "", chan: []const u8 = "", maxz: ?u32 = null };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: pd-prod-desc help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--logs-ters")) { args.ters = true; continue; } if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
if (std.mem.eql(u8, item, "--pool")) { args.pool = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--from")) { args.from = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--nich")) { args.nich = try takz(argv, &indx); if (!cfgz.idOk(args.nich)) return badz("--nich needs 4 lowercase letters", args.nich); continue; } if (std.mem.eql(u8, item, "--chan")) { args.chan = try takz(argv, &indx); if (!cfgz.idOk(args.chan)) return badz("--chan needs 4 lowercase letters", args.chan); continue; }
if (std.mem.eql(u8, item, "--max")) { const text = try takz(argv, &indx); const valu = std.fmt.parseInt(u32, text, 10) catch return badz("--max needs a whole number 1-100000", text); if (valu < 1 or valu > CF.maxz) return badz("--max needs a whole number 1-100000", text); args.maxz = valu; continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; continue; } if (std.mem.eql(u8, args.cmdz, "show") and args.code.len == 0) { if (item.len > CF.codm) return badz("a product code is up to 64 characters", item); args.code = item; continue; } return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); if (args.from.len > 0 and !std.mem.eql(u8, args.cmdz, "scrb")) return badz("--from works only with scrb", args.from); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
