// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pick the channel row, language and label wording; detect a label
// Flo: find channel > check kind > pick language > pick bot or both wording > search text for it
// I/O: Conf + channel/kind/lang/ai (caller) > Pick (slices into Conf) or typed error; text > bool
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
pub const Pick = struct { row: cfgz.Chan, kind: []const u8, lang: []const u8, labl: []const u8, both: bool, sepa: []const u8, tail: bool };
fn inzz(list: []const []const u8, item: []const u8) bool { for (list) |each| if (std.mem.eql(u8, each, item)) return true; return false; }
fn pickText(conf: cfgz.Conf, row: cfgz.Chan, engl: bool, both: bool) []const u8 { if (engl) { return if (both) row.both_engl orelse conf.both_engl else row.botz_engl orelse conf.botz_engl; } return if (both) row.both_viet orelse conf.both_viet else row.botz_viet orelse conf.botz_viet; }
fn sepaOf(conf: cfgz.Conf, kind: []const u8) []const u8 { if (std.mem.eql(u8, kind, "mesg")) return conf.sepa_mesg; if (std.mem.eql(u8, kind, "post")) return conf.sepa_post; return conf.sepa_adsz; }
pub fn pickFind(conf: cfgz.Conf, chan: []const u8, kind: []const u8, lang: ?[]const u8, ai: bool) !Pick { var found: ?cfgz.Chan = null; for (conf.chan_list) |row| { if (std.mem.eql(u8, row.chan_name, chan)) found = row; } const row = found orelse return error.NoChan; if (!inzz(row.kind_list, kind)) return error.NoKind; const lanz = lang orelse row.lang_dflt orelse conf.lang_dflt; const engl = std.mem.eql(u8, lanz, "engl"); if (!engl and !std.mem.eql(u8, lanz, "viet")) return error.BadLang; const labl = pickText(conf, row, engl, ai); if (labl.len == 0) return error.NoLabl; return .{ .row = row, .kind = kind, .lang = lanz, .labl = labl, .both = ai, .sepa = sepaOf(conf, kind), .tail = std.mem.eql(u8, row.posi_labl, "tail") }; }
fn atPosi(pick: Pick, text: []const u8, labl: []const u8) bool { return if (pick.tail) std.mem.endsWith(u8, text, labl) else std.mem.startsWith(u8, text, labl); }
pub fn hasLabl(conf: cfgz.Conf, pick: Pick, text: []const u8) bool { const body = std.mem.trim(u8, text, " \t\r\n"); if (atPosi(pick, body, pick.labl)) return true; if (pick.both) return false; const engl = std.mem.eql(u8, pick.lang, "engl"); return atPosi(pick, body, pickText(conf, pick.row, engl, true)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
