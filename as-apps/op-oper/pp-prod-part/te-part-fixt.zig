// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: a scratch data root with a fake joined DB and the category rules
// Flo: init > seed > build / save against .zig-cache/tmp
// I/O: scratch folder under .zig-cache/tmp > SQLite files; never the real data root
// Run: used by ru-part-main-test.zig, ru-desc-main-test.zig, te-exez-part-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const main = @import("ru-part-main.zig");
pub const PART = "pa_test01"; pub const FOLD = "a000/b000/c000";
pub const CATE = "\"nich_list\":{\"cars\":{\"cate_list\":{\"group\":{\"from\":\"group\"},\"brand\":{\"from\":\"bran\"},\"body\":{\"from\":\"spec:body_type\"},\"price\":{\"from\":\"price\",\"band_list\":[500,1000],\"unit\":1000000}}}}";
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, dirz: dirs.Dirs, conf: cfgz.Conf, root: []const u8 = "", tena: []const u8 = "",
pub fn init(self: *Fx) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); self.root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); const absz = try std.Io.Dir.cwd().realPathFileAlloc(std.testing.io, self.root, aa); self.tena = try std.fs.path.join(aa, &.{ absz, "part" });
const root = try std.json.Stringify.valueAlloc(aa, self.tena, .{}); const text = try std.fmt.allocPrint(aa, "{{\"data_loca_wind\":{s},\"data_loca_unix\":{s},\"part_iden\":\"" ++ PART ++ "\",\"part_fold\":\"" ++ FOLD ++ "\",{s}}}", .{ root, root, CATE }); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = try self.confPath(), .data = text }); self.conf = try cfgz.confPars(aa, text); self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "/h", "cars"); }
pub fn deinit(self: *Fx) void { self.tmpz.cleanup(); self.ar.deinit(); }
pub fn confPath(self: *Fx) ![]const u8 { return std.fmt.allocPrint(self.ar.allocator(), "{s}/c.json", .{self.root}); }
pub fn exec(self: *Fx, path: []const u8, sqlz: [:0]const u8) !void { try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(path).?); var db = try sq.Db.open(try self.ar.allocator().dupeSentinel(u8, path, 0)); defer db.close(); try db.exec(sqlz); }
// p1 Kia in two groups (600m, suv) · p2 Honda in one 1-1 chat (no price, sheet hidden) · p3 no brand, one group twice (1500m, no sheet) · p4 leftover (no live post, no brand): never counted · p2 has no live post but a brand: kept
pub fn seed(self: *Fx) !void { try self.exec(self.dirz.dbin, "CREATE TABLE prod_full(prod_priv TEXT, prod_publ TEXT, stat TEXT, bran TEXT, modl TEXT, year INTEGER, trim TEXT, engn TEXT, from_name TEXT, pric_publ INTEGER, spec_iden TEXT); CREATE TABLE pm_sigh(prod_priv TEXT, acct TEXT, thre_iden TEXT, here INTEGER);" ++
"INSERT INTO prod_full VALUES('pr_p1','cars_AAAA_AAAA','draf','kia','morning',2020,'','','An',600000000,'s1'),('pr_p2','cars_BBBB_BBBB','redy','honda','city',2021,'','','Binh',0,'s2'),('pr_p3','cars_CCCC_CCCC','sold','','',0,'','','',1500000000,''),('pr_p4','cars_DDDD_DDDD','hide','','',0,'','','',0,'');" ++
"INSERT INTO pm_sigh VALUES('pr_p1','a','g1',1),('pr_p1','a','g2',1),('pr_p2','a','u1',0),('pr_p3','a','g1',1),('pr_p3','a','g1',1),('pr_p4','a','g1',0);");
try self.exec(self.dirz.dbin, "CREATE TABLE zalo_thre(acct TEXT, iden TEXT, name TEXT, grpz INTEGER); INSERT INTO zalo_thre VALUES('a','g1','Cho Xe',1),('a','g2','Xe Cu',1),('a','u1','Mr Binh',0);");
try self.exec(self.dirz.dbin, "CREATE TABLE pt_spec(spec_iden TEXT, here INTEGER); CREATE TABLE pt_spev(spec_iden TEXT, name TEXT, valu TEXT); INSERT INTO pt_spec VALUES('s1',1),('s2',0); INSERT INTO pt_spev VALUES('s1','body_type','suv'),('s2','body_type','sedan');"); }
// sale copy for p1 and p2 (p3 has none); the 'hist' row is an old version and must never be read
pub fn copies(self: *Fx) !void { try self.exec(self.dirz.dbin, "CREATE TABLE desc_copy(prod_priv TEXT, prod_publ TEXT, chan TEXT, titl TEXT, capt TEXT, time_updt INTEGER, stat TEXT);" ++
"INSERT INTO desc_copy VALUES('pr_p1','cars_AAAA_AAAA','shor','Kia 2020','Nguồn một, 600.000 km.'||char(10)||char(10)||'Sale: 600 triệu - Zalo: 0900 - Code: cars_AAAA_AAAA.',2,'curr'),('pr_p1','cars_AAAA_AAAA','shor','Kia cu','Nguồn cũ.'||char(10)||char(10)||'Sale: 700 triệu - Zalo: 0900 - Code: cars_AAAA_AAAA.',9,'hist'),('pr_p2','cars_BBBB_BBBB','shor','Honda 2020','Nguồn hai, 700.000 km.'||char(10)||char(10)||'Sale: Liên hệ - Zalo: 0900 - Code: cars_BBBB_BBBB.',1,'curr');"); }
pub fn build(self: *Fx) !main.Built { return main.build(self.ar.allocator(), std.testing.io, self.dirz, cfgz.nichGet(self.conf, "cars").?); }
pub fn has(_: *Fx, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
