// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test fixture: the shipped config pointed at a scratch data root, our DB path, and a seeded scratch DB (template + 2 items + values) built through the store layer
// Flo: init (tmp dir + shipped conf + scratch paths) > seed > the module under test > deinit
// I/O: .zig-cache/tmp/<random> only; never the real data root
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const st = @import("st-temp-sqli.zig");
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, root: []const u8, conf: cfgz.Conf, dirz: dirs.Dirs,
pub fn init(self: *Fx) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); const cwdz = try std.process.currentPathAlloc(std.testing.io, aa); self.root = try std.fs.path.join(aa, &.{ cwdz, ".zig-cache", "tmp", &self.tmpz.sub_path });
self.conf = try cfgz.confLoad(aa, std.testing.io, "aa-conf-main.json"); self.conf.spec_call = .{}; const tena = try std.fs.path.join(aa, &.{ self.root, "tena" }); self.conf.data_loca_wind = tena; self.conf.data_loca_unix = tena; self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "", "cars"); }
pub fn deinit(self: *Fx) void { self.tmpz.cleanup(); self.ar.deinit(); }
pub fn nich(self: *Fx) cfgz.Nich { return self.conf.nich_list.map.get("cars").?; }
// a built DB: the shipped template, old-00000001 (main, 3 values), old-00000002 (off, 1 value), old-00000009 (here=0, no value)
pub fn seed(self: *Fx) !void { const aa = self.ar.allocator(); try std.Io.Dir.cwd().createDirPath(std.testing.io, self.dirz.data); var out = try st.Out.open(aa, self.dirz.outz); defer out.close(); _ = try out.tmplLoad(aa, self.nich().tmpl_list, 1);
_ = try out.itemPut(.{ .iden = "old-00000001", .sorc = "old", .oldc = "zal-car00000001c", .file = "/x/1.txt", .shaz = "aa", .fold = "main", .post = "261015_100000", .last = "", .twin = 1 }, 1); _ = try out.itemPut(.{ .iden = "old-00000002", .sorc = "old", .oldc = "zal-car00000002c", .file = "/x/off/2.txt", .shaz = "bb", .fold = "off", .post = "261016_100000", .last = "", .twin = 0 }, 1); _ = try out.itemPut(.{ .iden = "old-00000009", .sorc = "old", .oldc = "00000009", .file = "/x/9.txt", .shaz = "cc", .fold = "main", .post = "", .last = "", .twin = 0, .here = 0 }, 1);
_ = try out.valuPut("old-00000001", "bran_name", "Mazda", "old", 1); _ = try out.valuPut("old-00000001", "gear_type", "auto", "old", 1); _ = try out.valuPut("old-00000001", "odom_kmzz", "52000", "old", 1); _ = try out.valuPut("old-00000002", "bran_name", "Kia", "old", 1); }
// one raw value row, for chek gap tests (orphan field, private field, value not allowed)
pub fn rawValu(self: *Fx, iden: []const u8, name: []const u8, valu: []const u8) !void { var out = try st.Out.open(self.ar.allocator(), self.dirz.outz); defer out.close(); _ = try out.valuPut(iden, name, valu, "old", 2); }
pub fn has(self: *Fx, path: []const u8) bool { _ = self; _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
