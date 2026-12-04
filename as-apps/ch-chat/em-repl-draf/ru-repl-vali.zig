// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Every input value check: item line, draft text, owner, mark kind
// Flo: check id / kind / channel-for-kind / star / text / ctx / time shape > parse one JSONL line > compare two lines for repeat/clash
// I/O: Conf + raw text (caller) > a checked Line, or a typed Erro
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .minz = 1767225600000, .skew = 300000 };
pub const Line = struct { evid: []const u8, kind: []const u8, chan: []const u8, cid: []const u8, text: []const u8 = "", star: u8 = 0, ctx: []const u8 = "", at: i64 };
pub const CHAT = [_][]const u8{ "msgr", "zalo", "site", "mail" };
pub const REVI = [_][]const u8{ "gbiz", "fbpg", "shop" };
pub const STAT = [_][]const u8{ "open", "new", "draf", "sent", "drop", "late" };
fn inLis(lisz: []const []const u8, word: []const u8) bool { for (lisz) |item| if (std.mem.eql(u8, item, word)) return true; return false; }
pub fn isChat(kind: []const u8) bool { return std.mem.eql(u8, kind, "chat"); }
pub fn kindChek(kind: []const u8) !void { if (!isChat(kind) and !std.mem.eql(u8, kind, "revi")) return error.BadKind; }
pub fn chanAny(chan: []const u8) !void { if (!inLis(&CHAT, chan) and !inLis(&REVI, chan)) return error.BadChan; }
pub fn chanFits(kind: []const u8, chan: []const u8) !void { if (!inLis(if (isChat(kind)) &CHAT else &REVI, chan)) return error.BadChan; }
pub fn statChek(stat: []const u8) !void { if (!inLis(&STAT, stat)) return error.BadStat; }
pub fn markChek(kind: []const u8) !void { if (!std.mem.eql(u8, kind, "sent") and !std.mem.eql(u8, kind, "drop")) return error.BadKind; }
fn idzzOkay(text: []const u8, maxz: u32) bool { if (text.len == 0 or text.len > maxz) return false; for (text) |chrz| { const okay = std.ascii.isAlphanumeric(chrz) or chrz == '.' or chrz == '_' or chrz == ':' or chrz == '-'; if (!okay) return false; } return true; }
pub fn plainOkay(text: []const u8, maxz: u32) bool { if (text.len > maxz or !std.unicode.utf8ValidateSlice(text)) return false; for (text) |chrz| { if ((chrz < 0x20 and chrz != '\n' and chrz != '\r' and chrz != '\t') or chrz == 0x7f) return false; } return true; }
pub fn evidChek(evid: []const u8, conf: cfgz.Conf) !void { if (!idzzOkay(evid, conf.idzz_byte_maxz)) return error.BadEvid; }
pub fn cidzChek(cidz: []const u8, conf: cfgz.Conf) !void { if (!idzzOkay(cidz, conf.idzz_byte_maxz)) return error.BadCidz; }
pub fn starChek(kind: []const u8, star: u8) !void { if (isChat(kind) and star != 0) return error.BadStar; if (!isChat(kind) and (star < 1 or star > 5)) return error.BadStar; }
pub fn textChek(kind: []const u8, text: []const u8, conf: cfgz.Conf) !void { if (!plainOkay(text, conf.text_byte_maxz)) return error.BadText; if (isChat(kind) and std.mem.trim(u8, text, " \t\r\n").len == 0) return error.BadText; }
pub fn ctxzChek(ctxz: []const u8, conf: cfgz.Conf) !void { if (!plainOkay(ctxz, conf.ctxz_byte_maxz)) return error.BadCtxz; }
pub fn drafChek(draf: []const u8, conf: cfgz.Conf) !void { if (!plainOkay(draf, conf.draf_byte_maxz) or std.mem.trim(u8, draf, " \t\r\n").len == 0) return error.BadDraf; }
pub fn ownrChek(ownr: []const u8, conf: cfgz.Conf) !void { if (std.mem.trim(u8, ownr, " \t").len == 0 or !plainOkay(ownr, conf.ownr_byte_maxz) or std.mem.indexOfAny(u8, ownr, "\r\n\t") != null) return error.BadOwnr; }
pub fn timzChek(timz: i64, nowz: i64) !void { if (timz < CF.minz) return error.BadTimz; if (timz > nowz + CF.skew) return error.BadTimz; }
pub fn lineChek(conf: cfgz.Conf, line: Line, nowz: i64) !void { try evidChek(line.evid, conf); try kindChek(line.kind); try chanFits(line.kind, line.chan); try cidzChek(line.cid, conf); try starChek(line.kind, line.star); try textChek(line.kind, line.text, conf); try ctxzChek(line.ctx, conf); try timzChek(line.at, nowz); }
pub fn linePars(allo: std.mem.Allocator, text: []const u8) !Line { return std.json.parseFromSliceLeaky(Line, allo, text, .{ .ignore_unknown_fields = false }) catch error.BadLine; }
pub fn sameLine(left: Line, righ: Line) bool { return std.mem.eql(u8, left.kind, righ.kind) and std.mem.eql(u8, left.chan, righ.chan) and std.mem.eql(u8, left.cid, righ.cid) and std.mem.eql(u8, left.text, righ.text) and left.star == righ.star and std.mem.eql(u8, left.ctx, righ.ctx) and left.at == righ.at; }
pub fn duezOf(conf: cfgz.Conf, kind: []const u8, at: i64) i64 { const secs: i64 = if (isChat(kind)) conf.chat_duez_secs else conf.revi_duez_secs; return at + secs * 1000; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
