// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command line words > Args: one command, flags in any order, show takes one item id, spec takes a verb (+ a file for load, a key for show)
// Flo: each word > flag (bool or with a value) or command or its words > dry-run + live together = usage error
// I/O: argv (no exe name) > Args; error BadUsage with a log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .idenmax = 40 };
pub const Args = struct { cmdz: []const u8 = "", ters: bool = false, verb: []const u8 = "", word: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, maxz: u32 = 0, nich: []const u8 = "", conf: []const u8 = "", pools: [64][]const u8 = undefined, npool: usize = 0, iden: []const u8 = "" };
pub const VERB = [_][]const u8{ "load", "sync", "find", "miss", "show", "list" };
fn verbOk(word: []const u8) bool { for (VERB) |one| { if (std.mem.eql(u8, one, word)) return true; } return false; }
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: pt-prod-temp help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
// an item id: lowercase letters, digits and dashes, like old-00000038
pub fn idenOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.idenmax) return false; for (text) |chr| { if (!(chr >= 'a' and chr <= 'z') and !std.ascii.isDigit(chr) and chr != '-') return false; } return true; }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (std.mem.eql(u8, item, "--logs-ters")) { args.ters = true; continue; } if (std.mem.eql(u8, item, "--json")) { args.json = true; continue; } if (std.mem.eql(u8, item, "--live")) { args.live = true; continue; } if (std.mem.eql(u8, item, "--dry-run")) { args.dryz = true; continue; } if (std.mem.eql(u8, item, "--max")) { args.maxz = std.fmt.parseInt(u32, try takz(argv, &indx), 10) catch return badz("--max needs a number 1-1000", argv[indx]); if (args.maxz == 0 or args.maxz > 1000) return badz("--max needs a number 1-1000", argv[indx]); continue; } if (std.mem.eql(u8, item, "--help") or std.mem.eql(u8, item, "-h")) { args.helz = true; continue; }
if (std.mem.eql(u8, item, "--pool")) { if (args.npool == args.pools.len) return badz("too many --pool", item); args.pools[args.npool] = try takz(argv, &indx); args.npool += 1; continue; } if (std.mem.eql(u8, item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (std.mem.eql(u8, item, "--nich")) { args.nich = try takz(argv, &indx); if (!cfgz.idOk(args.nich)) return badz("--nich needs 4 lowercase letters", args.nich); continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; continue; } if (std.mem.eql(u8, args.cmdz, "show") and args.iden.len == 0) { if (!idenOk(item)) return badz("an item id is lowercase letters, digits and dashes (like old-00000038)", item); args.iden = item; continue; }
if (std.mem.eql(u8, args.cmdz, "spec") and args.verb.len == 0) { if (!verbOk(item)) return badz("spec takes load, sync, find, miss, show or list", item); args.verb = item; continue; } if (std.mem.eql(u8, args.cmdz, "spec") and args.word.len == 0 and (std.mem.eql(u8, args.verb, "load") or std.mem.eql(u8, args.verb, "show"))) { args.word = item; continue; } return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
