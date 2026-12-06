// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Move the old data folder into the partner tree, never delete
// Flo: old store rows > new store (one transaction) > profile folder > consent copy
// I/O: old root (caller) + Dirs + acct > Migr counts; dry-run unless live; the old mess.db stays where it is
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const st = @import("st-mess-data.zig"); const dirz = @import("cf-dirs-main.zig");
const CF = .{ .dbold = "stat/mess.db", .cons = "stat/consent.txt", .prof = "prof", .done = "migr:db" };
pub const Migr = struct { rows: i64 = 0, prof: bool = false, cons: bool = false, db: bool = false };
fn exists(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
fn sqlQuo(allo: std.mem.Allocator, text: []const u8) ![]u8 { var out: std.ArrayList(u8) = .empty; for (text) |chr| { if (chr == '\'') try out.append(allo, '\''); try out.append(allo, chr); } return out.items; }
fn countOld(allo: std.mem.Allocator, oldp: []const u8) !i64 { const pth = try std.fmt.allocPrintSentinel(allo, "{s}", .{oldp}, 0); var old = try sq.Db.open(pth); defer old.close(); var stm = try old.prep("SELECT COUNT(*) FROM line;"); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
fn dbImport(gpaz: std.mem.Allocator, dirs: dirz.Dirs, acct: []const u8, oldp: []const u8) !i64 { var aren = std.heap.ArenaAllocator.init(gpaz); defer aren.deinit(); const allo = aren.allocator(); var sto = try st.Stor.open(gpaz, dirs.dbzz, acct); defer sto.close(); if (std.mem.eql(u8, try sto.metGet(allo, CF.done), "done")) return 0;
const att = try std.fmt.allocPrintSentinel(allo, "ATTACH DATABASE '{s}' AS olds;", .{try sqlQuo(allo, oldp)}, 0); try sto.dbzz.exec(att); defer { sto.dbzz.exec("DETACH DATABASE olds;") catch {}; } const cnt = try sto.countOf("SELECT COUNT(*) FROM olds.line;");
const sqlz = try std.fmt.allocPrintSentinel(allo, "INSERT INTO thre(acct, iden, name, grpz, numm, tsms) SELECT '{0s}', thre, name, grpz, numm, tsms FROM olds.conv; INSERT INTO mess(acct, thre_iden, mess_iden, from_iden, from_name, time_sent, time_capt, kind, text, quot, vers) SELECT '{0s}', l.thre, l.idzz, l.frmz, l.name, l.tsms, l.adds, l.kind, l.body, l.quot, l.vers FROM olds.line l WHERE l.rowi = (SELECT MAX(rowi) FROM olds.line WHERE thre=l.thre AND idzz=l.idzz); INSERT INTO vers(acct, thre_iden, mess_iden, vers, from_iden, from_name, time_sent, kind, text, quot, time_capt) SELECT '{0s}', thre, idzz, vers, frmz, name, tsms, kind, body, quot, adds FROM olds.line ORDER BY rowi; INSERT INTO metz(acct, keyz, valu) SELECT '{0s}', keyz, valu FROM olds.metz; INSERT INTO metz(acct, keyz, valu) VALUES('{0s}', '{1s}', 'done');", .{ acct, CF.done }, 0);
try sto.begin(); errdefer sto.rollback(); try sto.dbzz.exec(sqlz); try sto.commit(); return cnt; }
pub fn migrRun(gpaz: std.mem.Allocator, iozz: std.Io, dirs: dirz.Dirs, acct: []const u8, from: []const u8, live: bool) !Migr { var aren = std.heap.ArenaAllocator.init(gpaz); defer aren.deinit(); const allo = aren.allocator(); const cwdz = std.Io.Dir.cwd(); var out: Migr = .{};
const oldp = try std.fs.path.join(allo, &.{ from, CF.dbold }); if (exists(iozz, oldp)) { out.rows = if (live) try dbImport(gpaz, dirs, acct, oldp) else try countOld(allo, oldp); out.db = out.rows > 0; }
const fprof = try std.fs.path.join(allo, &.{ from, CF.prof }); const tprof = try dirz.profOf(allo, dirs, acct); if (exists(iozz, fprof) and !exists(iozz, tprof)) { if (live) { try cwdz.createDirPath(iozz, dirs.prof); try std.Io.Dir.rename(cwdz, fprof, cwdz, tprof, iozz); } out.prof = true; }
const fcon = try std.fs.path.join(allo, &.{ from, CF.cons }); if (exists(iozz, fcon) and !exists(iozz, dirs.cons)) { if (live) { try cwdz.createDirPath(iozz, dirs.data); const txt = try cwdz.readFileAlloc(iozz, fcon, allo, .limited(256)); try cwdz.writeFile(iozz, .{ .sub_path = dirs.cons, .data = txt }); } out.cons = true; }
return out; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
