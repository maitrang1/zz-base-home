// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command line words > Args: one command, flags in any order, show takes one bundle id, down takes it as --bund
// Flo: each word > flag (bool or with a value) or command or the one bundle id > dry-run + live together = usage error
// I/O: argv (no exe name) > Args; error BadUsage with a log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .maxz = 1000 };
pub const Args = struct { cmdz: []const u8 = "", ters: bool = false, json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, gone: bool = false, movd: bool = false, nich: []const u8 = "", conf: []const u8 = "", pool: []const u8 = "", iden: []const u8 = "", only: []const u8 = "", bund: []const u8 = "", maxz: ?u32 = null };
fn hashOk(list: []const u8) bool { var iter = std.mem.splitScalar(u8, list, ','); while (iter.next()) |one| { if (one.len != 64) return false; for (one) |chr| { if (!std.ascii.isDigit(chr) and (chr < 'a' or chr > 'f')) return false; } } return true; }
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: mb-medi-bund help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
fn idenOk(text: []const u8) bool { if (text.len != 16) return false; for (text) |chr| { if (!std.ascii.isDigit(chr) and (chr < 'a' or chr > 'f')) return false; } return true; }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--logs-ters")) { args.ters = true; continue; } if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--gone")) { args.gone = true; continue; } if (std.mem.eql(u8, item, "--moved")) { args.movd = true; continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
if (std.mem.eql(u8, item, "--pool")) { args.pool = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--nich")) { args.nich = try takz(argv, &indx); if (!cfgz.idOk(args.nich)) return badz("--nich needs 4 lowercase letters", args.nich); continue; }
if (std.mem.eql(u8, item, "--only")) { args.only = try takz(argv, &indx); if (!hashOk(args.only)) return badz("--only needs sha256 hashes (64 hex), comma separated", args.only); continue; }
if (std.mem.eql(u8, item, "--bund")) { args.bund = try takz(argv, &indx); if (!idenOk(args.bund)) return badz("a bundle id is 16 hex letters (0-9 a-f)", args.bund); continue; }
if (std.mem.eql(u8, item, "--max")) { const text = try takz(argv, &indx); const valu = std.fmt.parseInt(u32, text, 10) catch return badz("--max needs a whole number 1-1000", text); if (valu < 1 or valu > CF.maxz) return badz("--max needs a whole number 1-1000", text); args.maxz = valu; continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; continue; } if (std.mem.eql(u8, args.cmdz, "show") and args.iden.len == 0) { if (!idenOk(item)) return badz("a bundle id is 16 hex letters (0-9 a-f)", item); args.iden = item; continue; } return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
