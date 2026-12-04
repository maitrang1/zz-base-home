// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Every handoff event value check, one JSONL line
// Flo: check chan/kind/owner/reason/ctx/time shape > parse one JSONL line > compare two lines for repeat/clash
// I/O: Conf + raw text (caller) > a checked Line, or a typed Erro
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .minz = 1767225600000, .skew = 300000 };
pub const Line = struct { evid: []const u8, chan: []const u8, cid: []const u8, kind: []const u8, owner: []const u8 = "", reason: []const u8 = "", ctx: []const u8 = "", at: i64 };
const CHAN = [_][]const u8{ "msgr", "zalo", "site", "mail" };
const KIND = [_][]const u8{ "hand", "take", "done", "back" };
fn inLis(lisz: []const []const u8, word: []const u8) bool { for (lisz) |item| if (std.mem.eql(u8, item, word)) return true; return false; }
pub fn chanFind(chan: []const u8) !void { if (!inLis(&CHAN, chan)) return error.BadChan; }
pub fn kindChek(kind: []const u8) !void { if (!inLis(&KIND, kind)) return error.BadKind; }
fn idzzChek(text: []const u8, maxz: u32) bool { if (text.len == 0 or text.len > maxz) return false; for (text) |chrz| { const okay = std.ascii.isAlphanumeric(chrz) or chrz == '.' or chrz == '_' or chrz == ':' or chrz == '-'; if (!okay) return false; } return true; }
pub fn evidChek(evid: []const u8, conf: cfgz.Conf) !void { if (!idzzChek(evid, conf.idzz_byte_maxz)) return error.BadEvid; }
pub fn cidzChek(cidz: []const u8, conf: cfgz.Conf) !void { if (!idzzChek(cidz, conf.idzz_byte_maxz)) return error.BadCidz; }
pub fn ownrChek(kind: []const u8, ownr: []const u8, conf: cfgz.Conf) !void { const need = std.mem.eql(u8, kind, "take") or std.mem.eql(u8, kind, "done"); if (need and ownr.len == 0) return error.BadOwnr; if (!need and ownr.len > 0) return error.BadOwnr; if (ownr.len > conf.ownr_byte_maxz) return error.BadOwnr; }
pub fn rsnzChek(kind: []const u8, rsnz: []const u8, conf: cfgz.Conf) !void { if (!std.mem.eql(u8, kind, "hand") and rsnz.len > 0) return error.BadRsnz; if (rsnz.len > conf.rsnz_byte_maxz) return error.BadRsnz; }
pub fn ctxzChek(kind: []const u8, ctxz: []const u8, conf: cfgz.Conf) !void { if (!std.mem.eql(u8, kind, "hand") and ctxz.len > 0) return error.BadCtxz; if (ctxz.len > conf.ctxz_byte_maxz) return error.BadCtxz; }
pub fn timzChek(timz: i64, nowz: i64) !void { if (timz < CF.minz) return error.BadTimz; if (timz > nowz + CF.skew) return error.BadTimz; }
pub fn lineChek(conf: cfgz.Conf, line: Line, nowz: i64) !void { try evidChek(line.evid, conf); try chanFind(line.chan); try cidzChek(line.cid, conf); try kindChek(line.kind); try ownrChek(line.kind, line.owner, conf); try rsnzChek(line.kind, line.reason, conf); try ctxzChek(line.kind, line.ctx, conf); try timzChek(line.at, nowz); }
pub fn linePars(allo: std.mem.Allocator, text: []const u8) !Line { return std.json.parseFromSliceLeaky(Line, allo, text, .{ .ignore_unknown_fields = false }) catch error.BadLine; }
pub fn sameLine(left: Line, righ: Line) bool { return std.mem.eql(u8, left.chan, righ.chan) and std.mem.eql(u8, left.cid, righ.cid) and std.mem.eql(u8, left.kind, righ.kind) and std.mem.eql(u8, left.owner, righ.owner) and std.mem.eql(u8, left.reason, righ.reason) and std.mem.eql(u8, left.ctx, righ.ctx) and left.at == righ.at; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
