// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Check and clean one lead event before any write
// Flo: parse JSONL line > check ids, source, tag, name > clean phone + email > consent pair > hash
// I/O: JSON text or flags (caller) > clean Line (arena owned) or a typed error
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .minz = 1767225600000, .skew = 300000, .digs = 8, .digx = 15, .mail = 254, .locl = 64, .sepz = "\x1f" };
pub const Line = struct { evid: []const u8, src: []const u8, tag: []const u8, name: []const u8 = "", phon: []const u8 = "", mail: []const u8 = "", cid: []const u8 = "", purp: []const u8 = "", word: []const u8 = "", at: i64 };
pub const SRCZ = [_][]const u8{ "form", "qrcd", "msgr", "zalo", "site", "mail", "adsz", "call" };
fn inLis(lisz: []const []const u8, word: []const u8) bool { for (lisz) |item| if (std.mem.eql(u8, item, word)) return true; return false; }
pub fn srczChek(srcz: []const u8) !void { if (!inLis(&SRCZ, srcz)) return error.BadSrcz; }
fn idzzOkay(text: []const u8, maxz: u32) bool { if (text.len == 0 or text.len > maxz) return false; for (text) |chrz| { const okay = std.ascii.isAlphanumeric(chrz) or chrz == '.' or chrz == '_' or chrz == ':' or chrz == '-'; if (!okay) return false; } return true; }
pub fn evidChek(evid: []const u8, conf: cfgz.Conf) !void { if (!idzzOkay(evid, conf.idzz_byte_maxz)) return error.BadEvid; }
pub fn tagzChek(tagz: []const u8, conf: cfgz.Conf) !void { if (!idzzOkay(tagz, conf.tagz_byte_maxz)) return error.BadTagz; }
pub fn cidzChek(cidz: []const u8, conf: cfgz.Conf) !void { if (cidz.len > 0 and !idzzOkay(cidz, conf.idzz_byte_maxz)) return error.BadCidz; }
fn textOkay(text: []const u8, maxz: u32) bool { if (text.len > maxz or !std.unicode.utf8ValidateSlice(text)) return false; for (text) |chrz| if (chrz < 32 or chrz == 127) return false; return true; }
pub fn nameNorm(name: []const u8, conf: cfgz.Conf) ![]const u8 { const trim = std.mem.trim(u8, name, " "); if (!textOkay(trim, conf.name_byte_maxz)) return error.BadName; return trim; }
pub fn consChek(purp: []const u8, word: []const u8, conf: cfgz.Conf) !void { if (purp.len == 0 and word.len == 0) return; if (purp.len == 0 or !cfgz.purpHave(conf, purp)) return error.BadPurp; if (std.mem.trim(u8, word, " ").len == 0 or !textOkay(word, conf.word_byte_maxz)) return error.BadWord; }
pub fn timzChek(timz: i64, nowz: i64) !void { if (timz < CF.minz) return error.BadTimz; if (timz > nowz + CF.skew) return error.BadTimz; }
pub fn phonNorm(allo: std.mem.Allocator, raw: []const u8, ctry: []const u8) ![]const u8 { if (raw.len == 0) return ""; if (raw.len > 40) return error.BadPhon; var digs: std.ArrayList(u8) = .empty; var plus = false; for (raw, 0..) |chrz, indx| { if (chrz == '+' and indx == 0) { plus = true; continue; } if (chrz == ' ' or chrz == '-' or chrz == '.' or chrz == '(' or chrz == ')') continue; if (!std.ascii.isDigit(chrz)) return error.BadPhon; try digs.append(allo, chrz); } const body = digs.items;
const full: []const u8 = if (plus) body else if (std.mem.startsWith(u8, body, "00")) body[2..] else if (body.len > 0 and body[0] == '0') try std.mem.concat(allo, u8, &.{ ctry, body[1..] }) else if (std.mem.startsWith(u8, body, ctry) and body.len >= ctry.len + CF.digs) body else return error.BadPhon;
if (full.len < CF.digs or full.len > CF.digx or full[0] == '0') return error.BadPhon; return std.mem.concat(allo, u8, &.{ "+", full }); }
pub fn mailNorm(allo: std.mem.Allocator, raw: []const u8) ![]const u8 { const trim = std.mem.trim(u8, raw, " "); if (trim.len == 0) return ""; if (trim.len < 3 or trim.len > CF.mail) return error.BadMail; const atzz = std.mem.indexOfScalar(u8, trim, '@') orelse return error.BadMail; if (std.mem.lastIndexOfScalar(u8, trim, '@').? != atzz) return error.BadMail; const locl = trim[0..atzz]; const domn = trim[atzz + 1 ..]; if (locl.len == 0 or locl.len > CF.locl or domn.len < 3) return error.BadMail; if (std.mem.indexOfScalar(u8, domn, '.') == null or domn[0] == '.' or domn[domn.len - 1] == '.' or std.mem.indexOf(u8, domn, "..") != null) return error.BadMail; for (trim) |chrz| { if (chrz <= 32 or chrz >= 127 or chrz == '"' or chrz == ',' or chrz == '<' or chrz == '>' or chrz == '\\') return error.BadMail; } return std.ascii.allocLowerString(allo, trim); }
pub fn lineNorm(allo: std.mem.Allocator, conf: cfgz.Conf, line: Line, nowz: i64) !Line { try evidChek(line.evid, conf); try srczChek(line.src); try tagzChek(line.tag, conf); try cidzChek(line.cid, conf); try consChek(line.purp, line.word, conf); try timzChek(line.at, nowz); var outp = line; outp.name = try nameNorm(line.name, conf); outp.phon = try phonNorm(allo, line.phon, conf.phon_ctry_code); outp.mail = try mailNorm(allo, line.mail); if (outp.phon.len == 0 and outp.mail.len == 0) return error.BadNoky; return outp; }
pub fn linePars(allo: std.mem.Allocator, text: []const u8) !Line { return std.json.parseFromSliceLeaky(Line, allo, text, .{ .ignore_unknown_fields = false }) catch error.BadLine; }
pub fn lineHash(allo: std.mem.Allocator, line: Line) ![]const u8 { var shaz = std.crypto.hash.sha2.Sha256.init(.{}); for ([_][]const u8{ line.src, line.tag, line.name, line.phon, line.mail, line.cid, line.purp, line.word }) |part| { shaz.update(part); shaz.update(CF.sepz); } var dige: [32]u8 = undefined; shaz.final(&dige); return std.fmt.allocPrint(allo, "{x}", .{&dige}); }
pub fn consHave(line: Line) bool { return line.purp.len > 0; }
pub fn maskPhon(allo: std.mem.Allocator, phon: []const u8) ![]const u8 { if (phon.len < 8) return allo.dupe(u8, phon); return std.fmt.allocPrint(allo, "{s}****{s}", .{ phon[0..4], phon[phon.len - 3 ..] }); }
pub fn maskMail(allo: std.mem.Allocator, mail: []const u8) ![]const u8 { const atzz = std.mem.indexOfScalar(u8, mail, '@') orelse return allo.dupe(u8, mail); if (atzz == 0) return allo.dupe(u8, mail); return std.fmt.allocPrint(allo, "{c}***{s}", .{ mail[0], mail[atzz..] }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
