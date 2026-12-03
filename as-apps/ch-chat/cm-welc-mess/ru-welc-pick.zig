// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Choose the best template for a source tag and build the welcome
// Flo: try tag+lang, tag+default lang, *+lang, *+default lang > first active hit > fill {name} > Welc struct
// I/O: Dbzz + tag, channel, language, name (caller) > Hit + Welc (arena owned)
// ===================================================================
const std = @import("std"); const sqli = @import("st-welc-sqli.zig"); const tmpl = @import("st-welc-tmpl.zig"); const vali = @import("ru-welc-vali.zig"); const cfgz = @import("cf-conf-load.zig");
pub const Hit = struct { tmpl: tmpl.Tmpl, levl: u8 };
pub const Welc = struct { tagz: []const u8, tmtg: []const u8, chan: []const u8, lang: []const u8, tkey: i64, levl: i64, text: []const u8, repl: []const vali.Repl, botz: bool = true, evid: []const u8, cidz: []const u8, repe: bool = false };
pub fn find(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, conf: cfgz.Conf, tagz: []const u8, chan: []const u8, lang: []const u8) !?Hit { const dflt = conf.lang_dflt; const star = std.mem.eql(u8, tagz, "*"); const samz = std.mem.eql(u8, lang, dflt); var levl: u8 = 0; while (levl < 4) : (levl += 1) { if (star and levl >= 2) break; if (samz and (levl == 1 or levl == 3)) continue; const tag2 = if (levl < 2) tagz else "*"; const lan2 = if (levl % 2 == 0) lang else dflt; if (try tmpl.findLive(dbzz, allo, tag2, chan, lan2)) |gotz| return .{ .tmpl = gotz, .levl = levl }; } return null; }
pub fn welcBuil(allo: std.mem.Allocator, conf: cfgz.Conf, hitz: Hit, tagz: []const u8, evid: []const u8, cidz: []const u8, name: []const u8) !Welc { const raws = try vali.replRead(allo, hitz.tmpl.repl); const reps = try allo.alloc(vali.Repl, raws.len); for (raws, 0..) |one, indx| reps[indx] = .{ .title = one.title, .payload = try vali.paylFill(allo, one.payload, tagz) }; const text = try vali.bodyFill(allo, hitz.tmpl.body, if (name.len > 0) name else conf.name_dflt); return .{ .tagz = tagz, .tmtg = hitz.tmpl.tagz, .chan = hitz.tmpl.chan, .lang = hitz.tmpl.lang, .tkey = hitz.tmpl.keyz, .levl = hitz.levl, .text = text, .repl = reps, .evid = evid, .cidz = cidz }; }
pub fn inptKeyz(allo: std.mem.Allocator, tagz: []const u8, chan: []const u8, lang: []const u8, cidz: []const u8, name: []const u8) ![]const u8 { return std.fmt.allocPrint(allo, "{s}|{s}|{s}|{s}|{s}", .{ tagz, chan, lang, cidz, name }); }
pub fn quieHold(lastz: ?i64, nowz: i64, hour: u32) bool { const lazt = lastz orelse return false; if (hour == 0) return false; const spnz: i64 = @as(i64, hour) * 3600000; return nowz - lazt < spnz; }
pub fn welcJson(allo: std.mem.Allocator, welc: Welc) ![]const u8 { return std.json.Stringify.valueAlloc(allo, welc, .{}); }
pub fn welcRead(allo: std.mem.Allocator, json: []const u8) !Welc { return std.json.parseFromSliceLeaky(Welc, allo, json, .{ .allocate = .alloc_always }) catch return error.SqliStep; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
