// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Brief table: put, get, list
// Flo: put compares the body > same (no write), created (v1) or updated (v+1)
// I/O: Dbzz + brief name and canonical JSON body (caller) > Brow, outcome, version
// ===================================================================
const std = @import("std"); const sqli = @import("st-find-sqli.zig");
pub const Brow = struct { name: []const u8, body: []const u8, verz: i64 };
pub const Kind = enum { created, updated, same };
pub const Puto = struct { kind: Kind, verz: i64 };
fn rowRead(stmt: *sqli.Stmt, allo: std.mem.Allocator) !Brow { return .{ .name = try allo.dupe(u8, stmt.colzText(0)), .body = try allo.dupe(u8, stmt.colzText(1)), .verz = stmt.colzIntz(2) }; }
pub fn get(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, name: []const u8) !?Brow { var stmt = try dbzz.prep("SELECT name,body,verz FROM brie WHERE name=?1;"); defer stmt.fini(); try stmt.bindText(1, name); if (!try stmt.step()) return null; return try rowRead(&stmt, allo); }
pub fn all(dbzz: *sqli.Dbzz, allo: std.mem.Allocator) ![]Brow { var stmt = try dbzz.prep("SELECT name,body,verz FROM brie ORDER BY name;"); defer stmt.fini(); var outp: std.ArrayList(Brow) = .empty; while (try stmt.step()) try outp.append(allo, try rowRead(&stmt, allo)); return outp.items; }
pub fn put(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, name: []const u8, body: []const u8, nowz: i64) !Puto { if (try get(dbzz, allo, name)) |oldz| { if (std.mem.eql(u8, oldz.body, body)) return .{ .kind = .same, .verz = oldz.verz }; var stmt = try dbzz.prep("UPDATE brie SET body=?2,verz=verz+1,updt=?3 WHERE name=?1;"); defer stmt.fini(); try stmt.bindText(1, name); try stmt.bindText(2, body); try stmt.bindIntz(3, nowz); _ = try stmt.step(); return .{ .kind = .updated, .verz = oldz.verz + 1 }; }
var stmt = try dbzz.prep("INSERT INTO brie(name,body,verz,updt) VALUES(?1,?2,1,?3);"); defer stmt.fini(); try stmt.bindText(1, name); try stmt.bindText(2, body); try stmt.bindIntz(3, nowz); _ = try stmt.step(); return .{ .kind = .created, .verz = 1 }; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT COUNT(*) FROM brie;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
