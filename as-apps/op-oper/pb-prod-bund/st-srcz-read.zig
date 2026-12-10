// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read-only access to the 2 sources: the niche text DB (vi-text-clea: text, extr_fina or extr, metz) and the Zalo store (za-zalo-mess v2: vers)
// Flo: open both read-only > check shape > watermark (vi-text-clea cursor) + identity > text lines and photo lines after our cursor up to the watermark > one text with its fields > source clock
// I/O: 2 SQLite paths (caller) > rows (allocator owned); never writes, no pragma on the sources
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
const CF = .{ .zsch = 2, .clok = 200, .skip = [_][]const u8{ "acct", "thre_iden", "mess_iden", "rowi", "warn", "src" } };
const SQ = .{ .has = "SELECT 1 FROM sqlite_master WHERE name=? AND type=?;", .meta = "SELECT valu FROM metz WHERE keyz=?;", .txts = "SELECT rowi, acct, thre_iden, mess_iden, from_iden, from_name, time_sent, kind, recl FROM text WHERE rowi > ? AND rowi <= ? ORDER BY rowi;", .tone = "SELECT text_clea, recl FROM text WHERE acct=? AND thre_iden=? AND mess_iden=?;",
.phos = "SELECT rowi, acct, thre_iden, mess_iden, vers, from_iden, from_name, time_sent, kind FROM vers WHERE rowi > ? AND rowi <= ? AND (kind='photo' OR kind='recl' OR vers='recl') ORDER BY rowi;", .zmax = "SELECT COALESCE(MAX(rowi), 0) FROM vers;", .clok = "SELECT COALESCE(MAX(time_capt), 0) FROM (SELECT time_capt FROM vers WHERE rowi <= ? ORDER BY rowi DESC LIMIT 200);" };
pub const Fild = struct { name: []const u8, valu: []const u8 };
pub const Line = struct { rowi: i64, acct: []const u8, thre: []const u8, mess: []const u8, from: []const u8, name: []const u8, time: i64, kind: []const u8, recl: bool };
pub const Text = struct { text: []const u8, recl: bool, fild: []const Fild };
pub const Srcz = struct { nich: sq.Db, zalo: sq.Db, fsql: [:0]const u8,
fn hasObj(dbzz: *sq.Db, name: []const u8, kind: []const u8) !bool { var stm = try dbzz.prep(SQ.has); defer stm.fini(); try stm.bindText(1, name); try stm.bindText(2, kind); return stm.step(); }
// niche DB first (NoNiche), then the Zalo store (NoSource / SrcSchema); fields come from view extr_fina, or table extr for a price-only niche
pub fn open(nicz: [:0]const u8, srcz: [:0]const u8) !Srcz { var nich = sq.Db.openRo(nicz) catch return error.NoNiche; errdefer nich.close(); const ftxt = hasObj(&nich, "text", "table") catch return error.NoNiche; const fmet = hasObj(&nich, "metz", "table") catch return error.NoNiche; if (!ftxt or !fmet) return error.NoNiche; const fsql: [:0]const u8 = if (try hasObj(&nich, "extr_fina", "view")) "SELECT * FROM extr_fina WHERE acct=? AND thre_iden=? AND mess_iden=?;" else if (try hasObj(&nich, "extr", "table")) "SELECT * FROM extr WHERE acct=? AND thre_iden=? AND mess_iden=?;" else return error.NoNiche;
var zalo = sq.Db.openRo(srcz) catch return error.NoSource; errdefer zalo.close(); const verz = zalo.verGet() catch return error.NoSource; if (verz != CF.zsch) return error.SrcSchema; return .{ .nich = nich, .zalo = zalo, .fsql = fsql }; }
pub fn close(self: *Srcz) void { self.nich.close(); self.zalo.close(); }
pub fn nichMeta(self: *Srcz, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.nich.prep(SQ.meta); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return allo.dupe(u8, stm.colText(0)); }
// the watermark: the last Zalo line vi-text-clea has synced into the niche DB (its cursor); 0 = never synced
pub fn waterGet(self: *Srcz, allo: std.mem.Allocator) !i64 { const text = try self.nichMeta(allo, "rowi"); if (text.len == 0) return 0; return std.fmt.parseInt(i64, text, 10) catch error.NoNiche; }
pub fn zaloMax(self: *Srcz) !i64 { var stm = try self.zalo.prep(SQ.zmax); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
// source clock: newest capture time among the last lines up to the watermark (no wall clock, so a re-run gives the same result)
pub fn clokGet(self: *Srcz, water: i64) !i64 { var stm = try self.zalo.prep(SQ.clok); defer stm.fini(); try stm.bindInt(1, water); if (!try stm.step()) return 0; return stm.colInt(0); }
fn lineRead(allo: std.mem.Allocator, stm: *sq.Stmt, zalo: bool) !Line { if (zalo) { const vers = stm.colText(4); const kind = stm.colText(8); const recl = std.mem.eql(u8, vers, "recl") or std.mem.eql(u8, kind, "recl"); return .{ .rowi = stm.colInt(0), .acct = try allo.dupe(u8, stm.colText(1)), .thre = try allo.dupe(u8, stm.colText(2)), .mess = try allo.dupe(u8, stm.colText(3)), .from = try allo.dupe(u8, stm.colText(5)), .name = try allo.dupe(u8, stm.colText(6)), .time = stm.colInt(7), .kind = if (recl) "recl" else "phot", .recl = recl }; }
return .{ .rowi = stm.colInt(0), .acct = try allo.dupe(u8, stm.colText(1)), .thre = try allo.dupe(u8, stm.colText(2)), .mess = try allo.dupe(u8, stm.colText(3)), .from = try allo.dupe(u8, stm.colText(4)), .name = try allo.dupe(u8, stm.colText(5)), .time = stm.colInt(6), .kind = if (std.mem.eql(u8, stm.colText(7), "card")) "card" else "text", .recl = stm.colInt(8) != 0 }; }
fn linesOf(allo: std.mem.Allocator, dbzz: *sq.Db, sqlz: [:0]const u8, from: i64, upto: i64, zalo: bool) ![]Line { var stm = try dbzz.prep(sqlz); defer stm.fini(); try stm.bindInt(1, from); try stm.bindInt(2, upto); var outp: std.ArrayList(Line) = .empty; while (try stm.step()) try outp.append(allo, try lineRead(allo, &stm, zalo)); return outp.items; }
pub fn textLines(self: *Srcz, allo: std.mem.Allocator, from: i64, upto: i64) ![]Line { return linesOf(allo, &self.nich, SQ.txts, from, upto, false); }
pub fn photLines(self: *Srcz, allo: std.mem.Allocator, from: i64, upto: i64) ![]Line { return linesOf(allo, &self.zalo, SQ.phos, from, upto, true); }
fn skipCol(name: []const u8) bool { for (CF.skip) |one| { if (std.mem.eql(u8, one, name)) return true; } return false; }
// one cleaned text and its non-empty fields (any column set: the niche decides); null = not in the niche DB
pub fn textOne(self: *Srcz, allo: std.mem.Allocator, acct: []const u8, thre: []const u8, mess: []const u8) !?Text { var stm = try self.nich.prep(SQ.tone); defer stm.fini(); try stm.bindText(1, acct); try stm.bindText(2, thre); try stm.bindText(3, mess); if (!try stm.step()) return null; const text = try allo.dupe(u8, stm.colText(0)); const recl = stm.colInt(1) != 0;
var fsm = try self.nich.prep(self.fsql); defer fsm.fini(); try fsm.bindText(1, acct); try fsm.bindText(2, thre); try fsm.bindText(3, mess); var fild: std.ArrayList(Fild) = .empty; if (try fsm.step()) { var col: c_int = 0; while (col < fsm.colCount()) : (col += 1) { const name = fsm.colName(col); if (skipCol(name) or fsm.colNull(col)) continue; try fild.append(allo, .{ .name = try allo.dupe(u8, name), .valu = try allo.dupe(u8, fsm.colText(col)) }); } } return .{ .text = text, .recl = recl, .fild = fild.items }; } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
