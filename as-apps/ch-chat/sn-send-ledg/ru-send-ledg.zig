// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Send ledger core: validate a job, fold rows per idem key, decide, fill command templates
// Flo: idOkay/textOkay > rowOf parses ndjson > fold keeps the last row per idem key > prior says none, dupe, unsure or retry > usedDay counts today's sends per channel > tmplFill swaps {cont} {chan} {purp} {kind} {text} in args after the first
// I/O: ledger bytes + keys + now (caller) > Last list, Prio, count; template + values > argv (arena owned)
// ===================================================================
const std = @import("std");
pub const Row = struct { ts_ms: i64, run: []const u8, idem: []const u8, st: []const u8, chan: []const u8, kind: []const u8, cont: []const u8, purp: []const u8, hash: []const u8, code: i32, note: []const u8 };
pub const Last = struct { idem: []const u8, st: []const u8, chan: []const u8, ts_first: i64, ts_last: i64, rows: usize };
pub const Prio = enum { none, dupe, unsure, retry };
pub const Vals = struct { cont: []const u8, chan: []const u8, purp: []const u8, kind: []const u8, text: []const u8 };
const DAYZ: i64 = 86400000;
const STAT = [_][]const u8{ "pend", "sent", "fail", "blok", "unsu" };
pub fn idOkay(idzz: []const u8) bool { if (idzz.len == 0 or idzz.len > 80) return false; for (idzz) |chrz| { if (!std.ascii.isAlphanumeric(chrz) and std.mem.indexOfScalar(u8, "_.:@+-", chrz) == null) return false; } return true; }
pub fn textOkay(text: []const u8, maxz: u32) bool { const trmd = std.mem.trim(u8, text, " \t\r\n"); return trmd.len > 0 and text.len <= maxz and std.unicode.utf8ValidateSlice(text); }
pub fn hashHex(text: []const u8) [64]u8 { var dige: [32]u8 = undefined; std.crypto.hash.sha2.Sha256.hash(text, &dige, .{}); return std.fmt.bytesToHex(dige, .lower); }
pub fn rowzMake(allo: std.mem.Allocator, row: Row) ![]const u8 { const jsnz = try std.json.Stringify.valueAlloc(allo, row, .{}); return std.fmt.allocPrint(allo, "{s}\n", .{jsnz}); }
pub fn rowOf(allo: std.mem.Allocator, line: []const u8) !Row { const row = std.json.parseFromSliceLeaky(Row, allo, line, .{ .allocate = .alloc_always }) catch return error.LedgerBad; for (STAT) |stat| { if (std.mem.eql(u8, row.st, stat)) return row; } return error.LedgerBad; }
pub fn rowsAll(allo: std.mem.Allocator, byte: []const u8) ![]const Row { var outz: std.ArrayList(Row) = .empty; var iter = std.mem.splitScalar(u8, byte, '\n'); while (iter.next()) |raw| { const line = std.mem.trim(u8, raw, " \t\r"); if (line.len == 0) continue; try outz.append(allo, try rowOf(allo, line)); } return outz.items; }
pub fn fold(allo: std.mem.Allocator, rows: []const Row) ![]const Last { var outz: std.ArrayList(Last) = .empty; for (rows) |row| { var hit = false; for (outz.items) |*lst| { if (std.mem.eql(u8, lst.idem, row.idem)) { lst.st = row.st; lst.ts_last = row.ts_ms; lst.rows += 1; hit = true; break; } } if (!hit) try outz.append(allo, .{ .idem = row.idem, .st = row.st, .chan = row.chan, .ts_first = row.ts_ms, .ts_last = row.ts_ms, .rows = 1 }); } return outz.items; }
pub fn lastRow(rows: []const Row, idem: []const u8) ?Row { var found: ?Row = null; for (rows) |row| { if (std.mem.eql(u8, row.idem, idem)) found = row; } return found; }
pub fn lastOf(lasts: []const Last, idem: []const u8) ?Last { for (lasts) |lst| { if (std.mem.eql(u8, lst.idem, idem)) return lst; } return null; }
pub fn prior(lasts: []const Last, idem: []const u8) Prio { const lst = lastOf(lasts, idem) orelse return .none; if (std.mem.eql(u8, lst.st, "sent")) return .dupe; if (std.mem.eql(u8, lst.st, "pend") or std.mem.eql(u8, lst.st, "unsu")) return .unsure; return .retry; }
pub fn usedDay(lasts: []const Last, chan: []const u8, now: i64) u32 { const day = @divFloor(now, DAYZ); var coun: u32 = 0; for (lasts) |lst| { if (!std.mem.eql(u8, lst.chan, chan) or @divFloor(lst.ts_first, DAYZ) != day) continue; if (std.mem.eql(u8, lst.st, "sent") or std.mem.eql(u8, lst.st, "pend") or std.mem.eql(u8, lst.st, "unsu")) coun += 1; } return coun; }
pub fn tmplFill(allo: std.mem.Allocator, tmpl: []const []const u8, vals: Vals) ![]const []const u8 { var outz: std.ArrayList([]const u8) = .empty; for (tmpl, 0..) |item, indx| { if (indx == 0) { try outz.append(allo, item); continue; } var cur = item; cur = try std.mem.replaceOwned(u8, allo, cur, "{cont}", vals.cont); cur = try std.mem.replaceOwned(u8, allo, cur, "{chan}", vals.chan); cur = try std.mem.replaceOwned(u8, allo, cur, "{purp}", vals.purp); cur = try std.mem.replaceOwned(u8, allo, cur, "{kind}", vals.kind); cur = try std.mem.replaceOwned(u8, allo, cur, "{text}", vals.text); try outz.append(allo, cur); } return outz.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
