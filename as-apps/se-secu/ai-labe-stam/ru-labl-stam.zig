// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build the stamped text: label at head or tail, never cut
// Flo: check text > pick wording > already labeled? keep > else join label and text > count chars > refuse over the limit
// I/O: Conf + Req (caller) > Outz (text, action, chars, label kind) or typed error
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const find = @import("ru-labl-find.zig");
pub const Req = struct { chan: []const u8, kind: []const u8, lang: ?[]const u8 = null, ai: bool = false, text: []const u8 };
pub const Act = enum { stamped, already };
pub const Outz = struct { text: []const u8, act: Act, chan: []const u8, kind: []const u8, lang: []const u8, labl: []const u8, chars: u64, limi: u32 };
fn textChek(conf: cfgz.Conf, text: []const u8) ![]const u8 { if (text.len > conf.text_byte_maxz or !std.unicode.utf8ValidateSlice(text)) return error.BadText; const trim = std.mem.trim(u8, text, " \t\r\n"); if (trim.len == 0) return error.BadText; return trim; }
pub fn stamp(allo: std.mem.Allocator, conf: cfgz.Conf, req: Req) !Outz { const body = try textChek(conf, req.text); const pick = try find.pickFind(conf, req.chan, req.kind, req.lang, req.ai); const same = find.hasLabl(conf, pick, body); const full = if (same) body else if (pick.tail) try std.fmt.allocPrint(allo, "{s}{s}{s}", .{ body, pick.sepa, pick.labl }) else try std.fmt.allocPrint(allo, "{s}{s}{s}", .{ pick.labl, pick.sepa, body }); const chrs = std.unicode.utf8CountCodepoints(full) catch return error.BadText; if (pick.row.limi_char > 0 and chrs >= pick.row.limi_char) return error.TooLong; return .{ .text = full, .act = if (same) .already else .stamped, .chan = pick.row.chan_name, .kind = pick.kind, .lang = pick.lang, .labl = if (pick.both) "both" else "botz", .chars = chrs, .limi = pick.row.limi_char }; }
pub fn chek(conf: cfgz.Conf, req: Req) !bool { const body = try textChek(conf, req.text); const pick = try find.pickFind(conf, req.chan, req.kind, req.lang, req.ai); return find.hasLabl(conf, pick, body); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
