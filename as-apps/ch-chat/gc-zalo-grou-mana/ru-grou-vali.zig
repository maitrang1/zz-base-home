// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Every input check (ids, names, members, words, text, times) and phone masking, plus the load-file line
// Flo: value + Conf > typed error or ok; mask hides digits of anything phone-like
// I/O: strings, numbers, Conf (ct, ru layers) > void or typed error; masked copy
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .minz = 1767225600000, .skew = 300000, .dayz = 86400000, .digz = 7, .keep = 3 };
pub const AUDI = [_][]const u8{ "cust", "deal", "work", "repe", "othr" };
pub const WANT = [_][]const u8{ "in", "out", "depu" };
pub const HAVE = [_][]const u8{ "unkn", "in", "out", "depu" };
pub const LIST = [_][]const u8{ "grup", "memb", "todo", "wait", "sent", "fail", "drop" };
pub const Line = struct { type: []const u8, gid: []const u8, who: []const u8 = "", want: []const u8 = "", have: []const u8 = "", pid: []const u8 = "", text: []const u8 = "", when: i64 = 0 };
pub fn inLis(lisz: []const []const u8, word: []const u8) bool { for (lisz) |item| if (std.mem.eql(u8, item, word)) return true; return false; }
// same char set as the send path's ids, so a group id can be its contact id
fn idzzOkay(text: []const u8, maxz: u32) bool { if (text.len == 0 or text.len > maxz) return false; for (text) |chrz| { if (!std.ascii.isAlphanumeric(chrz) and std.mem.indexOfScalar(u8, "_.:@+-", chrz) == null) return false; } return true; }
pub fn plainOkay(text: []const u8, maxz: u32) bool { if (text.len > maxz or !std.unicode.utf8ValidateSlice(text)) return false; for (text) |chrz| { if ((chrz < 0x20 and chrz != '\n' and chrz != '\r' and chrz != '\t') or chrz == 0x7f) return false; } return true; }
fn lineOkay(text: []const u8, maxz: u32) bool { return std.mem.trim(u8, text, " \t").len > 0 and plainOkay(text, maxz) and std.mem.indexOfAny(u8, text, "\r\n\t") == null and !std.mem.startsWith(u8, text, "-"); }
pub fn gidzChek(gidz: []const u8, conf: cfgz.Conf) !void { if (!idzzOkay(gidz, conf.idzz_byte_maxz)) return error.BadGidz; }
pub fn pidzChek(pidz: []const u8, conf: cfgz.Conf) !void { if (!idzzOkay(pidz, conf.idzz_byte_maxz)) return error.BadPidz; }
pub fn nameChek(name: []const u8, conf: cfgz.Conf) !void { if (!lineOkay(name, conf.name_byte_maxz)) return error.BadName; }
pub fn whozChek(whoz: []const u8, conf: cfgz.Conf) !void { if (!lineOkay(whoz, conf.whoz_byte_maxz)) return error.BadWhoz; }
pub fn audiChek(audi: []const u8) !void { if (!inLis(&AUDI, audi)) return error.BadAudi; }
pub fn wantChek(want: []const u8) !void { if (!inLis(&WANT, want)) return error.BadWant; }
pub fn haveChek(have: []const u8) !void { if (!inLis(&HAVE, have)) return error.BadHave; }
pub fn acctChek(acct: []const u8) !void { if (!cfgz.acctOkay(acct)) return error.BadAcct; }
pub fn statChek(stat: []const u8) !void { if (!std.mem.eql(u8, stat, "actv") and !std.mem.eql(u8, stat, "paus")) return error.BadKind; }
pub fn listChek(kind: []const u8) !void { if (!inLis(&LIST, kind)) return error.BadKind; }
// text reaches the Zalo agent as one argument: a leading "--" would read as a flag there
pub fn textChek(text: []const u8, conf: cfgz.Conf) !void { if (!plainOkay(text, conf.text_byte_maxz) or std.mem.trim(u8, text, " \t\r\n").len == 0 or std.mem.startsWith(u8, text, "--")) return error.BadText; }
pub fn ruleChek(rule: []const u8, conf: cfgz.Conf) !void { if (!plainOkay(rule, conf.rule_byte_maxz) or std.mem.startsWith(u8, rule, "--")) return error.BadRule; }
pub fn timzChek(timz: i64, nowz: i64) !void { if (timz < CF.minz or timz > nowz + CF.skew) return error.BadTimz; }
pub fn whenChek(when: i64, nowz: i64, conf: cfgz.Conf) !void { if (when < CF.minz or when > nowz + @as(i64, conf.when_days_maxz) * CF.dayz) return error.BadWhen; }
pub fn lineChek(conf: cfgz.Conf, line: Line, nowz: i64) !void { try gidzChek(line.gid, conf); if (std.mem.eql(u8, line.type, "memb")) { try whozChek(line.who, conf); try wantChek(line.want); if (line.have.len > 0) try haveChek(line.have); if (line.pid.len > 0 or line.text.len > 0 or line.when != 0) return error.BadLine; return; } if (std.mem.eql(u8, line.type, "post")) { try pidzChek(line.pid, conf); try textChek(line.text, conf); try whenChek(line.when, nowz, conf); if (line.who.len > 0 or line.want.len > 0 or line.have.len > 0) return error.BadLine; return; } return error.BadLine; }
pub fn linePars(allo: std.mem.Allocator, text: []const u8) !Line { return std.json.parseFromSliceLeaky(Line, allo, text, .{ .ignore_unknown_fields = false }) catch error.BadLine; }
// phone-like (7+ digits): keep only the last 3 digits, the rest become *
pub fn mask(allo: std.mem.Allocator, text: []const u8) ![]const u8 { var digs: usize = 0; for (text) |chrz| { if (std.ascii.isDigit(chrz)) digs += 1; } if (digs < CF.digz) return text; const outp = try allo.dupe(u8, text); var seen: usize = 0; for (outp) |*chrz| { if (!std.ascii.isDigit(chrz.*)) continue; seen += 1; if (seen <= digs - CF.keep) chrz.* = '*'; } return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
