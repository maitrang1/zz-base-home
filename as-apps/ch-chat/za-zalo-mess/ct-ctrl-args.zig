// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Parse command line: command and flags
// Flo: scan argv > flags set fields > first word is the command > typed usage error
// I/O: argv strings (caller) > Args struct
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
pub const Args = struct { cmd: []const u8 = "help", json: bool = false, yes: bool = false, force: bool = false, live: bool = false, conf: []const u8 = "", acct: []const u8 = "", from: []const u8 = "", days: u32 = 0, maxc: u32 = 0 };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: za-zalo-mess help"); return error.BadUsage; }
fn numz(argv: []const []const u8, idx: *usize) !u32 { const flag = argv[idx.*]; idx.* += 1; if (idx.* >= argv.len) return badz("missing value after", flag); return std.fmt.parseInt(u32, argv[idx.*], 10) catch return badz("not a number", argv[idx.*]); }
pub fn parse(argv: []const []const u8) !Args { var out: Args = .{}; var seen = false; var helpz = false; var idx: usize = 0; while (idx < argv.len) : (idx += 1) { const itm = argv[idx]; if (std.mem.eql(u8, itm, "--json")) { out.json = true; } else if (std.mem.eql(u8, itm, "--yes")) { out.yes = true; } else if (std.mem.eql(u8, itm, "--force")) { out.force = true; } else if (std.mem.eql(u8, itm, "--live")) { out.live = true; } else if (std.mem.eql(u8, itm, "--acct")) { idx += 1; if (idx >= argv.len) return badz("missing value after", itm); out.acct = argv[idx]; } else if (std.mem.eql(u8, itm, "--from")) { idx += 1; if (idx >= argv.len) return badz("missing value after", itm); out.from = argv[idx]; } else if (std.mem.eql(u8, itm, "--help") or std.mem.eql(u8, itm, "-h")) { helpz = true; } else if (std.mem.eql(u8, itm, "--conf")) { idx += 1; if (idx >= argv.len) return badz("missing value after", itm); out.conf = argv[idx]; } else if (std.mem.eql(u8, itm, "--days")) { out.days = try numz(argv, &idx); } else if (std.mem.eql(u8, itm, "--max-checks")) { out.maxc = try numz(argv, &idx); } else if (std.mem.startsWith(u8, itm, "--")) { return badz("unknown flag", itm); } else if (!seen) { out.cmd = itm; seen = true; } else return badz("extra word", itm); } if (helpz) out.cmd = "help"; return out; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
