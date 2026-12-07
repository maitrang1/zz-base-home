// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Check one pay-link event before any write, per kind
// Flo: parse JSONL line > check ids, time > check the fields each kind needs and refuse the rest > hash
// I/O: JSON text or flags (caller) > checked Line or a typed error
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .minz = 1767225600000, .skew = 300000, .urlx = 500, .code = 9007199254740991, .sepz = "\x1f", .pref = "https://" };
pub const Line = struct { evid: []const u8, kind: []const u8, ord: []const u8 = "", chan: []const u8 = "", cid: []const u8 = "", amnt: i64 = 0, desc: []const u8 = "", url: []const u8 = "", code: i64 = 0, expi: i64 = 0, at: i64 };
pub const KIND = [_][]const u8{ "ask", "link", "paid", "canc", "expd" };
pub const CHAN = [_][]const u8{ "msgr", "zalo", "site" };
fn inLis(lisz: []const []const u8, word: []const u8) bool { for (lisz) |item| if (std.mem.eql(u8, item, word)) return true; return false; }
fn eq(left: []const u8, righ: []const u8) bool { return std.mem.eql(u8, left, righ); }
pub fn kindChek(kind: []const u8) !void { if (!inLis(&KIND, kind)) return error.BadKind; }
pub fn chanChek(chan: []const u8) !void { if (!inLis(&CHAN, chan)) return error.BadChan; }
fn idzzOkay(text: []const u8, maxz: u32) bool { if (text.len == 0 or text.len > maxz) return false; for (text) |chrz| { const okay = std.ascii.isAlphanumeric(chrz) or chrz == '.' or chrz == '_' or chrz == ':' or chrz == '-'; if (!okay) return false; } return true; }
pub fn evidChek(evid: []const u8, conf: cfgz.Conf) !void { if (!idzzOkay(evid, conf.idzz_byte_maxz)) return error.BadEvid; }
pub fn ordrChek(ordr: []const u8, conf: cfgz.Conf) !void { if (!idzzOkay(ordr, conf.idzz_byte_maxz)) return error.BadOrdr; }
pub fn timzChek(timz: i64, nowz: i64) !void { if (timz < CF.minz) return error.BadTimz; if (timz > nowz + CF.skew) return error.BadTimz; }
pub fn amntChek(amnt: i64, conf: cfgz.Conf) !void { if (amnt < conf.amnt_minz or amnt > conf.amnt_maxz) return error.BadAmnt; }
pub fn descChek(desc: []const u8, conf: cfgz.Conf) !void { if (desc.len > conf.desc_byte_maxz) return error.BadDesc; for (desc) |chrz| if (chrz < 32 or chrz > 126) return error.BadDesc; }
pub fn urlzChek(urlz: []const u8, conf: cfgz.Conf) !void { if (urlz.len > CF.urlx or !std.mem.startsWith(u8, urlz, CF.pref)) return error.BadUrlz; for (urlz) |chrz| if (chrz <= 32 or chrz >= 127 or chrz == '"' or chrz == '<' or chrz == '>' or chrz == '\\') return error.BadUrlz; const rest = urlz[CF.pref.len..]; const endz = std.mem.indexOfAny(u8, rest, "/?#") orelse rest.len; const host = rest[0..endz]; if (std.mem.indexOfAny(u8, host, "@:") != null or !cfgz.hostHave(conf, host)) return error.BadUrlz; }
fn none(line: Line, chan: bool, amnt: bool, link: bool) !void { if (!chan and (line.chan.len > 0)) return error.BadChan; if (!chan and line.cid.len > 0) return error.BadCidz; if (!chan and line.desc.len > 0) return error.BadDesc; if (!amnt and line.amnt != 0) return error.BadAmnt; if (!link and line.url.len > 0) return error.BadUrlz; if (!link and line.expi != 0) return error.BadExpi; }
fn keyzChek(line: Line, conf: cfgz.Conf) !void { if (line.ord.len == 0 and line.code == 0) return error.BadOrdr; if (line.ord.len > 0) try ordrChek(line.ord, conf); if (line.code < 0 or line.code > CF.code) return error.BadCode; }
pub fn lineChek(conf: cfgz.Conf, line: Line, nowz: i64) !void { try evidChek(line.evid, conf); try kindChek(line.kind); try timzChek(line.at, nowz);
if (eq(line.kind, "ask")) { try ordrChek(line.ord, conf); try chanChek(line.chan); if (!idzzOkay(line.cid, conf.idzz_byte_maxz)) return error.BadCidz; try amntChek(line.amnt, conf); try descChek(line.desc, conf); if (line.code != 0) return error.BadCode; return none(line, true, true, false); }
if (eq(line.kind, "link")) { try ordrChek(line.ord, conf); try urlzChek(line.url, conf); if (line.code < 1 or line.code > CF.code) return error.BadCode; if (line.expi != 0 and line.expi <= line.at) return error.BadExpi; return none(line, false, false, true); }
try keyzChek(line, conf); if (eq(line.kind, "paid")) { try amntChek(line.amnt, conf); return none(line, false, true, false); } return none(line, false, false, false); }
pub fn linePars(allo: std.mem.Allocator, text: []const u8) !Line { return std.json.parseFromSliceLeaky(Line, allo, text, .{ .ignore_unknown_fields = false }) catch error.BadLine; }
pub fn lineHash(allo: std.mem.Allocator, line: Line) ![]const u8 { var shaz = std.crypto.hash.sha2.Sha256.init(.{}); const nums = try std.fmt.allocPrint(allo, "{d}|{d}|{d}", .{ line.amnt, line.code, line.expi }); for ([_][]const u8{ line.kind, line.ord, line.chan, line.cid, line.desc, line.url, nums }) |part| { shaz.update(part); shaz.update(CF.sepz); } var dige: [32]u8 = undefined; shaz.final(&dige); return std.fmt.allocPrint(allo, "{x}", .{&dige}); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
