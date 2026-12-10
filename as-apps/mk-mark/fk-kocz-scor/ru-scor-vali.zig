// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Clean and check every field of a creator numbers row or a creator selector
// Flo: trim + case fold + range check, one function per field; empty number means unknown (-1)
// I/O: raw text (caller) > clean values or a typed error
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const ml = @import("ru-scor-line.zig"); const type3 = @import("st-scor-type.zig");
const CF = .{ .hand = 64, .acctz = 100000, .growz = 10000 };
fn wordOf(list: []const []const u8, text: []const u8, err3: anyerror) ![]const u8 { const trim = std.mem.trim(u8, text, " \t"); for (list) |item| { if (std.ascii.eqlIgnoreCase(item, trim)) return item; } return err3; }
pub fn platCano(conf: cfgz.Conf, text: []const u8) ![]const u8 { return wordOf(conf.plat_list, text, error.BadPlat); }
pub fn handCano(allo: std.mem.Allocator, text: []const u8) ![]const u8 { var trim = std.mem.trim(u8, text, " \t"); if (trim.len > 0 and trim[0] == '@') trim = trim[1..]; if (trim.len == 0 or trim.len > CF.hand) return error.BadHand; const outp = try allo.alloc(u8, trim.len); for (trim, 0..) |chrz, indx| { const lowr = std.ascii.toLower(chrz); if (!std.ascii.isLower(lowr) and !std.ascii.isDigit(lowr) and lowr != '.' and lowr != '_' and lowr != '-') return error.BadHand; outp[indx] = lowr; } return outp; }
pub fn textCano(allo: std.mem.Allocator, text: []const u8, maxz: usize) ![]const u8 { const trim = std.mem.trim(u8, text, " \t\r\n"); if (trim.len > maxz or !std.unicode.utf8ValidateSlice(trim)) return error.BadText; const outp = try allo.alloc(u8, trim.len); var outn: usize = 0; for (trim) |chrz| { if (chrz == '\n' or chrz == '\r' or chrz == '\t') { if (outn > 0 and outp[outn - 1] != ' ') { outp[outn] = ' '; outn += 1; } } else if (chrz < 32 or chrz == 127) { return error.BadText; } else { outp[outn] = chrz; outn += 1; } } return outp[0..outn]; }
pub fn digiNum(text: []const u8, dflt: i64, maxz: i64) !i64 { const trim = std.mem.trim(u8, text, " \t"); if (trim.len == 0) return dflt; if (trim.len > 16) return error.BadNumb; var valu: i64 = 0; for (trim) |chrz| { if (!std.ascii.isDigit(chrz)) return error.BadNumb; valu = valu * 10 + (chrz - '0'); } if (valu > maxz) return error.BadNumb; return valu; }
pub const Fval = struct { plat: []const u8, hand: []const u8, fake: type3.Fake };
pub fn fakeMake(allo: std.mem.Allocator, conf: cfgz.Conf, raw: ml.Fow) !Fval { return .{ .plat = try platCano(conf, raw.plat), .hand = try handCano(allo, raw.hand), .fake = .{ .foll = try digiNum(raw.foll, -1, conf.cntz_maxz), .folg = try digiNum(raw.folg, -1, conf.cntz_maxz), .post = try digiNum(raw.post, -1, conf.cntz_maxz), .acct = try digiNum(raw.acct, -1, CF.acctz), .like = try digiNum(raw.like, -1, conf.cntz_maxz), .comm = try digiNum(raw.comm, -1, conf.cntz_maxz), .uniq = try digiNum(raw.uniq, -1, 100), .spam = try digiNum(raw.spam, -1, 100), .grow = try digiNum(raw.grow, -1, CF.growz), .bio = try digiNum(raw.bio, -1, 1), .pic = try digiNum(raw.pic, -1, 1), .note = try textCano(allo, raw.note, conf.text_byte_maxz) } }; }
pub const Sele = struct { plat: []const u8, hand: []const u8 };
pub fn seleParse(allo: std.mem.Allocator, conf: cfgz.Conf, text: []const u8) !Sele { const trim = std.mem.trim(u8, text, " \t"); const posz = std.mem.indexOfScalar(u8, trim, ':') orelse return error.NotFound; return .{ .plat = try platCano(conf, trim[0..posz]), .hand = try handCano(allo, trim[posz + 1 ..]) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
