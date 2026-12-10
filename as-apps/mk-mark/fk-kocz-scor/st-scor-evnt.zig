// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Event table: add once per id, list pending, mark sent
// Flo: insert-or-ignore on the unique id > pending in sequence order > mark sent up to a sequence
// I/O: Dbzz + id, kind, JSON body (caller) > Erow list, counts
// ===================================================================
const std = @import("std"); const sqli = @import("st-scor-sqli.zig");
pub const Erow = struct { seqz: i64, idkz: []const u8, kind: []const u8, body: []const u8 };
pub const Cnts = struct { pend: i64 = 0, sent: i64 = 0 };
pub fn add(dbzz: *sqli.Dbzz, idkz: []const u8, kind: []const u8, body: []const u8, nowz: i64) !bool { var stmt = try dbzz.prep("INSERT OR IGNORE INTO evnt(idkz,kind,body,timz,sent) VALUES(?1,?2,?3,?4,0);"); defer stmt.fini(); try stmt.bindText(1, idkz); try stmt.bindText(2, kind); try stmt.bindText(3, body); try stmt.bindIntz(4, nowz); _ = try stmt.step(); return dbzz.cha2() > 0; }
pub fn pending(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, maxz: u32) ![]Erow { var stmt = try dbzz.prep("SELECT seqz,idkz,kind,body FROM evnt WHERE sent=0 ORDER BY seqz LIMIT ?1;"); defer stmt.fini(); try stmt.bindIntz(1, maxz); var outp: std.ArrayList(Erow) = .empty; while (try stmt.step()) try outp.append(allo, .{ .seqz = stmt.colzIntz(0), .idkz = try allo.dupe(u8, stmt.colzText(1)), .kind = try allo.dupe(u8, stmt.colzText(2)), .body = try allo.dupe(u8, stmt.colzText(3)) }); return outp.items; }
pub fn markSent(dbzz: *sqli.Dbzz, upto: i64) !i64 { var stmt = try dbzz.prep("UPDATE evnt SET sent=1 WHERE sent=0 AND seqz<=?1;"); defer stmt.fini(); try stmt.bindIntz(1, upto); _ = try stmt.step(); return dbzz.cha2(); }
pub fn countPref(dbzz: *sqli.Dbzz, pref: []const u8) !i64 { var stmt = try dbzz.prep("SELECT COUNT(*) FROM evnt WHERE substr(idkz,1,length(?1))=?1;"); defer stmt.fini(); try stmt.bindText(1, pref); if (!try stmt.step()) return 0; return stmt.colzIntz(0); }
pub fn counts(dbzz: *sqli.Dbzz) !Cnts { return .{ .pend = try dbzz.pragGet("SELECT COUNT(*) FROM evnt WHERE sent=0;"), .sent = try dbzz.pragGet("SELECT COUNT(*) FROM evnt WHERE sent=1;") }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
