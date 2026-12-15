// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: a scratch data root with a fake joined DB, fake photo files whose content tells the fake AI what to answer
// Flo: init > seed > run against .zig-cache/tmp; a photo file holds "kind[:brand:model:conf]" or "gone"
// I/O: scratch folder under .zig-cache/tmp > SQLite files and photo files; never the real data root, never a real AI
// Run: used by ru-imgs-main-test.zig, te-exez-imgs-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const rule = @import("ru-imgs-rule.zig");
pub const PART = "pa_test01"; pub const FOLD = "a000/b000/c000";
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, dirz: dirs.Dirs, conf: cfgz.Conf, root: []const u8 = "", tena: []const u8 = "", seqn: i64 = 0,
pub fn init(self: *Fx, extra: []const u8) !void { self.seqn = 0; self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); self.root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); const absz = try std.Io.Dir.cwd().realPathFileAlloc(std.testing.io, self.root, aa); self.tena = try std.fs.path.join(aa, &.{ absz, "part" });
const root = try std.json.Stringify.valueAlloc(aa, self.tena, .{}); const text = try std.fmt.allocPrint(aa, "{{\"data_loca_wind\":{s},\"data_loca_unix\":{s},\"part_iden\":\"" ++ PART ++ "\",\"part_fold\":\"" ++ FOLD ++ "\",\"ai_on\":true,\"shot_maxz\":3,\"photo_maxz\":5{s}}}", .{ root, root, extra }); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = try self.confPath(), .data = text }); self.conf = try cfgz.confPars(aa, text); self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "/h", "cars"); }
pub fn deinit(self: *Fx) void { self.tmpz.cleanup(); self.ar.deinit(); }
pub fn confPath(self: *Fx) ![]const u8 { return std.fmt.allocPrint(self.ar.allocator(), "{s}/c.json", .{self.root}); }
pub fn exec(self: *Fx, path: []const u8, sqlz: [:0]const u8) !void { try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(path).?); var db = try sq.Db.open(try self.ar.allocator().dupeSentinel(u8, path, 0)); defer db.close(); try db.exec(sqlz); }
pub fn photo(self: *Fx, name: []const u8, text: []const u8) ![]const u8 { const aa = self.ar.allocator(); const path = try std.fs.path.join(aa, &.{ self.tena, "photos", name }); try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(path).?); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = path, .data = text }); return path; }
pub fn medi(self: *Fx, priv: []const u8, hash: []const u8, name: []const u8, text: []const u8) !void { const path = try self.photo(name, text); self.seqn += 1; const sqlz = try std.fmt.allocPrintSentinel(self.ar.allocator(), "INSERT INTO prod_medi VALUES('{s}','{s}',1,'{s}',{d});", .{ priv, hash, path, self.seqn }, 0); try self.exec(self.dirz.dbin, sqlz); }
// c1 draf (text toyota vios): 4 photos, one doc · c2 redy (text honda): 2 photos, one the same hash as c1's first (a repost) · c3 sold: skipped · c4 draf, no photos
pub fn seed(self: *Fx) !void { try self.exec(self.dirz.dbin, "CREATE TABLE prod_full(prod_priv TEXT, prod_publ TEXT, stat TEXT, bran TEXT, modl TEXT, time_last INTEGER); CREATE TABLE prod_medi(prod_priv TEXT, hash TEXT, here INTEGER, path TEXT, time_sent INTEGER); CREATE TABLE pt_spec(bran TEXT, modl TEXT, here INTEGER);" ++
"INSERT INTO prod_full VALUES('pr_1','cars_AAAA_AAAA','draf','toyota','vios',4),('pr_2','cars_BBBB_BBBB','redy','honda','',3),('pr_3','cars_CCCC_CCCC','sold','kia','morning',2),('pr_4','cars_DDDD_DDDD','draf','','',1);" ++
"INSERT INTO pt_spec VALUES('toyota','vios',1),('toyota','camry',1),('honda','city',1),('mazda','cx-5',1),('hidden','x',0);");
try self.medi("pr_1", "h1", "h1.jpg", "ext:toyota:vios:90:85:70"); try self.medi("pr_1", "h2", "h2.jpg", "ext"); try self.medi("pr_1", "h3", "h3.jpg", "int"); try self.medi("pr_1", "h4", "h4.jpg", "doc");
try self.medi("pr_2", "h1", "h1b.jpg", "ext:toyota:vios:90:85:70"); try self.medi("pr_2", "h5", "h5.png", "ext:honda:city:60:50:50"); try self.medi("pr_3", "h6", "h6.jpg", "ext"); }
pub fn has(_: *Fx, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
