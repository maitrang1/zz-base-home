// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Check every user value: tag, channel, text, quick replies, ids
// Flo: parse word > check chars, length, UTF-8 > check channel limits from Conf > typed error or clean value
// I/O: text + Conf (caller) > void, Chan, Repl list (arena owned) or a typed error
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .name = "{name}", .tagk = "{tag}", .pref = "cmwm", .pipz = '|', .star = "*" };
pub const Chan = enum { msgr, zalo, site };
pub const Lims = struct { body: u32, repl: u32, rtit: u32 };
pub const Repl = struct { title: []const u8, payload: []const u8 };
pub fn chanFind(text: []const u8) !Chan { return std.meta.stringToEnum(Chan, text) orelse error.BadChan; }
pub fn limsGetz(conf: cfgz.Conf, chan: Chan) Lims { return switch (chan) { .msgr => .{ .body = conf.msgr_body_maxz, .repl = conf.msgr_repl_maxz, .rtit = conf.msgr_rtit_maxz }, .zalo => .{ .body = conf.zalo_body_maxz, .repl = conf.zalo_repl_maxz, .rtit = conf.zalo_rtit_maxz }, .site => .{ .body = conf.site_body_maxz, .repl = conf.site_repl_maxz, .rtit = conf.site_rtit_maxz } }; }
fn tagzChar(chrz: u8) bool { return std.ascii.isLower(chrz) or std.ascii.isDigit(chrz) or chrz == '.' or chrz == '_' or chrz == '-'; }
fn idzzChar(chrz: u8) bool { return std.ascii.isAlphanumeric(chrz) or chrz == '.' or chrz == '_' or chrz == ':' or chrz == '-'; }
pub fn tagzChek(conf: cfgz.Conf, text: []const u8) !void { if (std.mem.eql(u8, text, CF.star)) return; if (text.len == 0 or text.len > conf.tagz_byte_maxz) return error.BadTagz; for (text) |chrz| { if (!tagzChar(chrz)) return error.BadTagz; } }
pub fn langChek(text: []const u8) !void { if (text.len != 2) return error.BadLang; for (text) |chrz| { if (!std.ascii.isLower(chrz)) return error.BadLang; } }
pub fn statChek(text: []const u8) !void { if (std.mem.eql(u8, text, "active") or std.mem.eql(u8, text, "paused")) return; return error.BadStat; }
fn idzzOkay(conf: cfgz.Conf, text: []const u8) bool { if (text.len == 0 or text.len > conf.idzz_byte_maxz) return false; for (text) |chrz| { if (!idzzChar(chrz)) return false; } return true; }
pub fn evidChek(conf: cfgz.Conf, text: []const u8) !void { if (!idzzOkay(conf, text)) return error.BadEvid; }
pub fn cidzChek(conf: cfgz.Conf, text: []const u8) !void { if (!idzzOkay(conf, text)) return error.BadCidz; }
fn codeCont(text: []const u8, newl: bool) ?u32 { const view = std.unicode.Utf8View.init(text) catch return null; var iter = view.iterator(); var cntz: u32 = 0; while (iter.nextCodepoint()) |cpzz| { if ((cpzz < 32 and !(newl and cpzz == '\n')) or cpzz == 127) return null; cntz += 1; } return cntz; }
pub fn nameChek(conf: cfgz.Conf, text: []const u8) !void { if (text.len == 0 or text.len > conf.name_byte_maxz) return error.BadName; if (codeCont(text, false) == null) return error.BadName; }
fn bracOkay(text: []const u8) bool { var indx: usize = 0; while (indx < text.len) { const chrz = text[indx]; if (chrz == '{') { if (!std.mem.startsWith(u8, text[indx..], CF.name)) return false; indx += CF.name.len; continue; } if (chrz == '}') return false; indx += 1; } return true; }
pub fn bodyChek(conf: cfgz.Conf, chan: Chan, text: []const u8) !void { if (std.mem.trim(u8, text, " \t\r\n").len == 0) return error.BadBody; const cntz = codeCont(text, true) orelse return error.BadBody; if (cntz > limsGetz(conf, chan).body) return error.BadBody; if (!bracOkay(text)) return error.BadBody; }
pub fn paylChek(conf: cfgz.Conf, text: []const u8) !void { if (text.len == 0) return error.BadRepl; var cntz: usize = 0; var indx: usize = 0; while (indx < text.len) { const chrz = text[indx]; if (chrz < 32 or chrz == 127 or chrz == '}') return error.BadRepl; if (chrz == '{') { if (!std.mem.startsWith(u8, text[indx..], CF.tagk)) return error.BadRepl; cntz += 1; indx += CF.tagk.len; continue; } indx += 1; } if (text.len - cntz * CF.tagk.len + cntz * conf.tagz_byte_maxz > conf.payl_byte_maxz) return error.BadRepl; }
fn replItem(allo: std.mem.Allocator, conf: cfgz.Conf, lims: Lims, indx: usize, item: []const u8) !Repl { const pipz = std.mem.indexOfScalar(u8, item, CF.pipz); const titl = std.mem.trim(u8, if (pipz) |pos| item[0..pos] else item, " \t"); const rawp = if (pipz) |pos| std.mem.trim(u8, item[pos + 1 ..], " \t") else ""; const cntz = codeCont(titl, false) orelse return error.BadRepl; if (cntz == 0 or cntz > lims.rtit) return error.BadRepl; const payl = if (rawp.len > 0) rawp else try std.fmt.allocPrint(allo, "{s}:{{tag}}:{d}", .{ CF.pref, indx + 1 }); try paylChek(conf, payl); return .{ .title = titl, .payload = payl }; }
pub fn replPars(allo: std.mem.Allocator, conf: cfgz.Conf, chan: Chan, items: []const []const u8) ![]Repl { const lims = limsGetz(conf, chan); if (items.len > lims.repl) return error.BadRepl; var outp: std.ArrayList(Repl) = .empty; for (items, 0..) |item, indx| { const one = try replItem(allo, conf, lims, indx, item); for (outp.items) |old| { if (std.mem.eql(u8, old.title, one.title)) return error.BadRepl; } try outp.append(allo, one); } return outp.items; }
pub fn replJson(allo: std.mem.Allocator, reps: []const Repl) ![]const u8 { return std.json.Stringify.valueAlloc(allo, reps, .{}); }
pub fn replRead(allo: std.mem.Allocator, json: []const u8) ![]Repl { return std.json.parseFromSliceLeaky([]Repl, allo, json, .{ .allocate = .alloc_always }) catch return error.BadRepl; }
fn textFill(allo: std.mem.Allocator, text: []const u8, keyz: []const u8, valu: []const u8) ![]u8 { var outp: std.ArrayList(u8) = .empty; var indx: usize = 0; while (indx < text.len) { if (std.mem.startsWith(u8, text[indx..], keyz)) { try outp.appendSlice(allo, valu); indx += keyz.len; continue; } try outp.append(allo, text[indx]); indx += 1; } return outp.items; }
pub fn bodyFill(allo: std.mem.Allocator, body: []const u8, name: []const u8) ![]u8 { return textFill(allo, body, CF.name, name); }
pub fn paylFill(allo: std.mem.Allocator, payl: []const u8, tagz: []const u8) ![]u8 { return textFill(allo, payl, CF.tagk, tagz); }
pub fn tmplChek(allo: std.mem.Allocator, conf: cfgz.Conf, tagz: []const u8, chan: []const u8, lang: []const u8, body: []const u8, repl: []const u8, stat: []const u8) !void { try tagzChek(conf, tagz); const chnz = try chanFind(chan); try langChek(lang); try statChek(stat); try bodyChek(conf, chnz, body); const reps = try replRead(allo, repl); const lims = limsGetz(conf, chnz); if (reps.len > lims.repl) return error.BadRepl; for (reps, 0..) |one, indx| { const cntz = codeCont(one.title, false) orelse return error.BadRepl; if (cntz == 0 or cntz > lims.rtit) return error.BadRepl; try paylChek(conf, one.payload); for (reps[0..indx]) |old| { if (std.mem.eql(u8, old.title, one.title)) return error.BadRepl; } } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
