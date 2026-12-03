// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Consent ledger core: validate an event, fold the ledger into a verdict
// Flo: evntMake checks ids, channel, purpose, source, wording > stateOf walks ndjson rows, last row for (contact, channel, purpose) wins, expiry applies to a grant
// I/O: Conf + fields (caller) > Evnt; ledger bytes + key + now (caller) > Verd (arena owned)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
pub const Evnt = struct { ts_ms: i64, run: []const u8, act: []const u8, cont: []const u8, chan: []const u8, purp: []const u8, src: []const u8, word: []const u8 };
pub const Stat = enum { granted, revoked, never, expired };
pub const Verd = struct { stat: Stat, last_ts: i64 = 0, src: []const u8 = "", word: []const u8 = "", rows: usize = 0 };
const DAYZ = 86400000;
pub fn idOkay(idzz: []const u8) bool { if (idzz.len == 0 or idzz.len > 80) return false; for (idzz) |chrz| { if (!std.ascii.isAlphanumeric(chrz) and std.mem.indexOfScalar(u8, "_.:@+-", chrz) == null) return false; } return true; }
pub fn keyChek(conf: cfgz.Conf, cont: []const u8, chan: []const u8, purp: []const u8) !void { if (!idOkay(cont)) return error.BadId; if (!cfgz.inLis(conf.chan_list, chan)) return error.NoChan; if (!cfgz.inLis(conf.purp_list, purp)) return error.NoPurp; }
pub fn evntMake(conf: cfgz.Conf, act: []const u8, cont: []const u8, chan: []const u8, purp: []const u8, src: []const u8, word: []const u8, mill: i64, runz: []const u8) !Evnt {
try keyChek(conf, cont, chan, purp); if (!cfgz.nameOkay(src)) return error.BadSrc;
const wrdz = std.mem.trim(u8, word, " \t\r\n"); const grnt = std.mem.eql(u8, act, "grant"); if (grnt and wrdz.len == 0) return error.BadWord; if (wrdz.len > conf.word_byte_maxz or !std.unicode.utf8ValidateSlice(wrdz)) return error.BadWord;
return .{ .ts_ms = mill, .run = runz, .act = act, .cont = cont, .chan = chan, .purp = purp, .src = src, .word = wrdz }; }
pub fn rowOf(allo: std.mem.Allocator, line: []const u8) !Evnt { const evn = std.json.parseFromSliceLeaky(Evnt, allo, line, .{ .allocate = .alloc_always }) catch return error.LedgerBad; if (!std.mem.eql(u8, evn.act, "grant") and !std.mem.eql(u8, evn.act, "revoke")) return error.LedgerBad; return evn; }
pub fn rowzMake(allo: std.mem.Allocator, evn: Evnt) ![]const u8 { const jsnz = try std.json.Stringify.valueAlloc(allo, evn, .{}); return std.fmt.allocPrint(allo, "{s}\n", .{jsnz}); }
fn matcz(evn: Evnt, cont: []const u8, chan: ?[]const u8, purp: ?[]const u8) bool { if (!std.mem.eql(u8, evn.cont, cont)) return false; if (chan) |chz| { if (!std.mem.eql(u8, evn.chan, chz)) return false; } if (purp) |puz| { if (!std.mem.eql(u8, evn.purp, puz)) return false; } return true; }
pub fn rowsOf(allo: std.mem.Allocator, byte: []const u8, cont: []const u8, chan: ?[]const u8, purp: ?[]const u8) ![]const Evnt { var outz: std.ArrayList(Evnt) = .empty; var iter = std.mem.splitScalar(u8, byte, '\n'); while (iter.next()) |raw| { const line = std.mem.trim(u8, raw, " \t\r"); if (line.len == 0) continue; const evn = try rowOf(allo, line); if (matcz(evn, cont, chan, purp)) try outz.append(allo, evn); } return outz.items; }
pub fn countRows(allo: std.mem.Allocator, byte: []const u8) !usize { var coun: usize = 0; var iter = std.mem.splitScalar(u8, byte, '\n'); while (iter.next()) |raw| { const line = std.mem.trim(u8, raw, " \t\r"); if (line.len == 0) continue; _ = try rowOf(allo, line); coun += 1; } return coun; }
pub fn stateOf(allo: std.mem.Allocator, conf: cfgz.Conf, byte: []const u8, cont: []const u8, chan: []const u8, purp: []const u8, now: i64) !Verd { const rows = try rowsOf(allo, byte, cont, chan, purp); if (rows.len == 0) return .{ .stat = .never }; const last = rows[rows.len - 1]; var stat: Stat = if (std.mem.eql(u8, last.act, "grant")) .granted else .revoked; if (stat == .granted and conf.expi_dayz > 0 and now - last.ts_ms > @as(i64, conf.expi_dayz) * DAYZ) stat = .expired; return .{ .stat = stat, .last_ts = last.ts_ms, .src = last.src, .word = last.word, .rows = rows.len }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
