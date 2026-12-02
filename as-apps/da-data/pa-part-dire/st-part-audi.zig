// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Append-only audit rows; personal fields stored as salted digests
// Flo: snapshot a row (digests for email, name, meta) > insert audit row in the caller's transaction
// I/O: Dbzz + Part + action (caller) > one audi row; JSON snapshot text
// ===================================================================
const std = @import("std"); const sqli = @import("st-part-sqli.zig"); const rows = @import("st-part-rows.zig");
const Snap = struct { stat: []const u8, verz: i64, host: []const u8, emal_dige: []const u8, name_dige: []const u8, phon_dige: []const u8, meta_dige: []const u8 };
pub fn digeOf(allo: std.mem.Allocator, salt: []const u8, text: []const u8) ![]const u8 { var hash = std.crypto.hash.sha2.Sha256.init(.{}); hash.update(salt); hash.update(":"); hash.update(text); var outp: [32]u8 = undefined; hash.final(&outp); const hexz = std.fmt.bytesToHex(outp[0..16].*, .lower); return allo.dupe(u8, &hexz); }
pub fn snapJson(allo: std.mem.Allocator, part: ?rows.Part) ![]const u8 { const part2 = part orelse return "{}"; const snap: Snap = .{ .stat = part2.stat, .verz = part2.verz, .host = part2.host, .emal_dige = try digeOf(allo, part2.pubi, part2.emal), .name_dige = try digeOf(allo, part2.pubi, part2.name), .phon_dige = try digeOf(allo, part2.pubi, part2.phon), .meta_dige = try digeOf(allo, part2.pubi, part2.meta) }; return std.json.Stringify.valueAlloc(allo, snap, .{}); }
pub fn auditPut(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, keyz: i64, actn: []const u8, timz: i64, runz: []const u8, befo: ?rows.Part, afte: ?rows.Part) !void { var stmt = try dbzz.prep("INSERT INTO audi(keyz,actn,timz,runz,befo,afte) VALUES(?1,?2,?3,?4,?5,?6);"); defer stmt.fini(); try stmt.bindIntz(1, keyz); try stmt.bindText(2, actn); try stmt.bindIntz(3, timz); try stmt.bindText(4, runz); try stmt.bindText(5, try snapJson(allo, befo)); try stmt.bindText(6, try snapJson(allo, afte)); _ = try stmt.step(); }
pub fn auditCnt(dbzz: *sqli.Dbzz, keyz: i64) !i64 { var stmt = try dbzz.prep("SELECT count(*) FROM audi WHERE keyz=?1;"); defer stmt.fini(); try stmt.bindIntz(1, keyz); _ = try stmt.step(); return stmt.colzIntz(0); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
