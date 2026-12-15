// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Parse command line: command, words and flags
// Flo: scan argv > flags set fields > first word = command, next two = sub-word and argument > typed usage error
// I/O: argv strings (caller) > Args struct
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
pub const Args = struct { cmd: []const u8 = "help", ters: bool = false, sub: []const u8 = "", argz: []const u8 = "", json: bool = false, live: bool = false, yes: bool = false, conf: []const u8 = "", from: []const u8 = "", to: []const u8 = "", vend: []const u8 = "" };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: da-loca-clou help"); return error.BadUsage; }
fn valz(argv: []const []const u8, idx: *usize) ![]const u8 { const flag = argv[idx.*]; idx.* += 1; if (idx.* >= argv.len) return badz("missing value after", flag); return argv[idx.*]; }
pub fn parse(argv: []const []const u8) !Args { var out: Args = .{}; var nwd: u32 = 0; var helpz = false; var idx: usize = 0; while (idx < argv.len) : (idx += 1) { const itm = argv[idx]; if (std.mem.eql(u8, itm, "--logs-ters")) { out.ters = true; } else if (std.mem.eql(u8, itm, "--json")) { out.json = true; } else if (std.mem.eql(u8, itm, "--live")) { out.live = true; } else if (std.mem.eql(u8, itm, "--yes")) { out.yes = true; } else if (std.mem.eql(u8, itm, "--help") or std.mem.eql(u8, itm, "-h")) { helpz = true; } else if (std.mem.eql(u8, itm, "--conf")) { out.conf = try valz(argv, &idx); } else if (std.mem.eql(u8, itm, "--from")) { out.from = try valz(argv, &idx); } else if (std.mem.eql(u8, itm, "--to")) { out.to = try valz(argv, &idx); } else if (std.mem.eql(u8, itm, "--vend")) { out.vend = try valz(argv, &idx); } else if (std.mem.startsWith(u8, itm, "--")) { return badz("unknown flag", itm); } else { switch (nwd) { 0 => out.cmd = itm, 1 => out.sub = itm, 2 => out.argz = itm, else => return badz("extra word", itm) } nwd += 1; } } if (helpz) out.cmd = "help"; return out; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
