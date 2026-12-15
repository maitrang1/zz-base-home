// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test fixture: a scratch data root with fake pm, mb, rank, desc, pt and zalo databases shaped like the real ones
// Flo: tmpDir > config (partner + data root) > seed each source > run the join > read back
// I/O: scratch folder only; never the real data root
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const sqli = @import("st-stor-sqli.zig"); const rj = @import("ru-join-main.zig");
const tt = std.testing;
pub const PART = "pa_test"; pub const FOLD = "a000/b000/c000";
pub const SORC = cfgz.SORC_DEF ++ [_]cfgz.Sorc{.{ .name = "pt", .base = .data, .path = "as-apps/op-oper/pt-prod-temp/pt-prod-temp-{nich}.db" }, .{ .name = "zalo", .path = "ch-chat/za-zalo-mess/data/st-mess-rawz.db" } };
// column from_name and pric stand for the private data: they must never reach sale_fina
const PMZZ: [:0]const u8 = "CREATE TABLE prod(prod_priv TEXT PRIMARY KEY, prod_publ TEXT, stat TEXT, bran TEXT, modl TEXT, trim TEXT, engn TEXT, year INTEGER, kmzz INTEGER, pric INTEGER, pric_publ INTEGER, from_name TEXT, odom_kmet INTEGER NOT NULL DEFAULT 0, cond_name TEXT NOT NULL DEFAULT '', loca_name TEXT NOT NULL DEFAULT '', spec_iden TEXT NOT NULL DEFAULT '', spec_fall INTEGER NOT NULL DEFAULT 0); CREATE VIEW prod_fina AS SELECT * FROM prod; CREATE TABLE medi(prod_priv TEXT, hash TEXT, byte INTEGER, time_sent INTEGER, urlz TEXT); CREATE TABLE metz(keyz TEXT, valu TEXT);" ++ "INSERT INTO prod(prod_priv,prod_publ,stat,bran,modl,trim,engn,year,kmzz,pric,pric_publ,from_name) VALUES('p1','C_1','live','kia','morning','s','1.25',2020,30000,900,300,'Secret Seller'),('p2','C_2','redy','kia','ray','','',2021,10000,800,250,'Secret Two'),('p3','C_3','sold','vf','vf8','plus','',2023,5000,1000,900,'Secret Three');" ++ "INSERT INTO medi VALUES('p1','h1',10,1,'u1'),('p1','h2',20,2,'u2'),('p2','h3',30,3,'u3');";
const MBZZ: [:0]const u8 = "CREATE TABLE medi(hash TEXT, file TEXT, time_dele INTEGER); CREATE VIEW file_list AS SELECT hash, MIN(file) AS file FROM medi WHERE time_dele=0 GROUP BY hash; INSERT INTO medi VALUES('h1','cars/h1/h1.jpg',0),('h2','cars/h2/h2.jpg',5),('h3','cars/h3/h3.jpg',0);";
const RANK: [:0]const u8 = "CREATE TABLE rank_fina(prod_priv TEXT, rank INTEGER, scor INTEGER, whyz TEXT, redy INTEGER, miss TEXT); INSERT INTO rank_fina VALUES('p2',1,80,'why two',0,'photos 1, year'),('p1',2,60,'why one',1,'');";
pub const RANK_OLD: [:0]const u8 = "DROP TABLE rank_fina; CREATE TABLE rank_fina(prod_priv TEXT, rank INTEGER, scor INTEGER, whyz TEXT); INSERT INTO rank_fina VALUES('p2',1,80,'why two'),('p1',2,60,'why one');";
const DESC: [:0]const u8 = "CREATE TABLE copy_fina(prod_priv TEXT, chan TEXT, titl TEXT, capt TEXT, vers INTEGER); INSERT INTO copy_fina VALUES('p1','shor','Kia Morning','nice',3),('p1','long','no','no',1); CREATE TABLE form(prod_priv TEXT, prod_publ TEXT, bran TEXT, modl TEXT, gear TEXT, fuel TEXT, body TEXT); INSERT INTO form VALUES('p1','C_1','Kia','Morning','auto','gaso','hatch'),('p2','C_2','Kia','Ray','','','');";
const PTZZ: [:0]const u8 = "CREATE TABLE spec(spec_iden TEXT, bran TEXT); INSERT INTO spec VALUES('kia|ray','kia');";
const ZALO: [:0]const u8 = "CREATE TABLE thre(iden TEXT, name TEXT); CREATE TABLE mess(iden INTEGER PRIMARY KEY AUTOINCREMENT, body TEXT); INSERT INTO thre VALUES('g1','Secret Group'); INSERT INTO mess(body) VALUES('Secret chat');";
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmp: std.testing.TmpDir, root: []const u8, conf: cfgz.Conf, dirz: dirs.Dirs,
pub fn init(self: *Fx) !void { self.ar = std.heap.ArenaAllocator.init(tt.allocator); const aa = self.ar.allocator(); self.tmp = tt.tmpDir(.{}); const cwdz = try std.process.currentPathAlloc(tt.io, aa); self.root = try std.fs.path.join(aa, &.{ cwdz, ".zig-cache", "tmp", &self.tmp.sub_path }); self.conf = .{ .data_loca_wind = self.root, .data_loca_unix = self.root, .part_iden = PART, .part_fold = FOLD, .sorc_list = &SORC }; self.dirz = try dirs.dirsOf(aa, self.conf, builtin.os.tag == .windows, "", "cars"); }
pub fn deinit(self: *Fx) void { self.tmp.cleanup(); self.ar.deinit(); }
pub fn pathOf(self: *Fx, name: []const u8) ![]const u8 { for (self.dirz.srcs) |src| { if (std.mem.eql(u8, src.name, name)) return src.path; } return error.NoSuchSorc; }
pub fn sql(self: *Fx, path: []const u8, text: [:0]const u8) !void { const aa = self.ar.allocator(); if (std.fs.path.dirname(path)) |dirz| try std.Io.Dir.cwd().createDirPath(tt.io, dirz); var dbzz = try sqli.Db.open(try aa.dupeSentinel(u8, path, 0)); defer dbzz.close(); try dbzz.exec(text); }
pub fn seed(self: *Fx) !void { for ([_]struct { name: []const u8, text: [:0]const u8 }{ .{ .name = "pm", .text = PMZZ }, .{ .name = "mb", .text = MBZZ }, .{ .name = "rank", .text = RANK }, .{ .name = "desc", .text = DESC }, .{ .name = "pt", .text = PTZZ }, .{ .name = "zalo", .text = ZALO } }) |one| try self.sql(try self.pathOf(one.name), one.text); }
pub fn run(self: *Fx, live: bool) !rj.Resu { return rj.joinRun(.{ .allo = self.ar.allocator(), .iozz = tt.io, .dirs = self.dirz, .stat = self.conf.sale_stat, .vers = "t", .live = live }); }
// first column of every row of a query on the joined DB, joined with ';'
pub fn read(self: *Fx, text: [:0]const u8) ![]const u8 { const aa = self.ar.allocator(); var dbzz = try sqli.Db.openRo(self.dirz.outz); defer dbzz.close(); var stmt = try dbzz.prep(text); defer stmt.fini(); var outp: std.ArrayList(u8) = .empty; var first = true; while (try stmt.step()) { if (!first) try outp.append(aa, ';'); first = false; try outp.appendSlice(aa, if (stmt.colNull(0)) "-" else stmt.colText(0)); } return outp.items; }
pub fn has(self: *Fx, path: []const u8) bool { _ = self; _ = std.Io.Dir.cwd().statFile(tt.io, path, .{}) catch return false; return true; }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
