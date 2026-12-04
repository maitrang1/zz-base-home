// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Check every event value: channel, kind, who, ids, time, one JSONL line
// Flo: parse word or JSON line > check chars, length, time window > typed error or clean value
// I/O: text + Conf (caller) > void, Chan, Line (arena owned) or a typed error
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const busi = @import("ru-time-busi.zig");
pub const CF = .{ .minz = 1767225600000, .skew = 300000 };
pub const Line = struct { evid: []const u8, chan: []const u8, cid: []const u8, kind: []const u8, who: []const u8 = "", at: i64 };
pub fn chanFind(text: []const u8) !busi.Chan { return std.meta.stringToEnum(busi.Chan, text) orelse error.BadChan; }
pub fn kindChek(text: []const u8) !void { if (std.mem.eql(u8, text, "in") or std.mem.eql(u8, text, "out") or std.mem.eql(u8, text, "done")) return; return error.BadKind; }
pub fn whozChek(kind: []const u8, whoz: []const u8) !void { if (whoz.len == 0) return; if (!std.mem.eql(u8, kind, "out")) return error.BadWhoz; if (std.mem.eql(u8, whoz, "bot") or std.mem.eql(u8, whoz, "human")) return; return error.BadWhoz; }
fn idzzChar(chrz: u8) bool { return std.ascii.isAlphanumeric(chrz) or chrz == '.' or chrz == '_' or chrz == ':' or chrz == '-'; }
fn idzzOkay(conf: cfgz.Conf, text: []const u8) bool { if (text.len == 0 or text.len > conf.idzz_byte_maxz) return false; for (text) |chrz| { if (!idzzChar(chrz)) return false; } return true; }
pub fn evidChek(conf: cfgz.Conf, text: []const u8) !void { if (!idzzOkay(conf, text)) return error.BadEvid; }
pub fn cidzChek(conf: cfgz.Conf, text: []const u8) !void { if (!idzzOkay(conf, text)) return error.BadCidz; }
pub fn timzChek(timz: i64, nowz: i64) !void { if (timz < CF.minz or timz > nowz + CF.skew) return error.BadTimz; }
pub fn lineChek(conf: cfgz.Conf, line: Line, nowz: i64) !void { _ = try chanFind(line.chan); try kindChek(line.kind); try whozChek(line.kind, line.who); try evidChek(conf, line.evid); try cidzChek(conf, line.cid); try timzChek(line.at, nowz); }
pub fn linePars(allo: std.mem.Allocator, text: []const u8) !Line { return std.json.parseFromSliceLeaky(Line, allo, text, .{ .allocate = .alloc_always }) catch return error.BadLine; }
pub fn sameLine(left: Line, righ: Line) bool { return std.mem.eql(u8, left.chan, righ.chan) and std.mem.eql(u8, left.cid, righ.cid) and std.mem.eql(u8, left.kind, righ.kind) and std.mem.eql(u8, left.who, righ.who) and left.at == righ.at; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
