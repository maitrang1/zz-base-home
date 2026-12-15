// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests of the raw run over fake DBs with a fake AI: dry-run, live, never overwrite, silent AI, no closing part
// Flo: fixture + fake bundles and messages > run > asserts on counts and files
// I/O: scratch folder only; no real AI, no real data
// Run: zig build test -Dfile=ru-rawz-main-test.zig
// ===================================================================
const std = @import("std"); const fx = @import("te-part-fixt.zig"); const main = @import("ru-rawz-main.zig"); const st = @import("st-part-sqli.zig"); const cfgz = @import("cf-conf-load.zig");
const tt = std.testing; const eq = tt.expectEqual;
fn none(_: std.mem.Allocator, _: std.Io, _: cfgz.Smar, _: []const u8, _: []const u8) anyerror![]const u8 { return "{\"cut\":[]}"; }
fn mute(_: std.mem.Allocator, _: std.Io, _: cfgz.Smar, _: []const u8, _: []const u8) anyerror![]const u8 { return error.AiFail; }
// p1 = two posts (the newer one wins) · p2 = one post · p3 = sold, left out
fn ready(f: *fx.Fx) !void { try f.seed(); const built = try f.build(); const aa = f.ar.allocator(); try std.Io.Dir.cwd().createDirPath(tt.io, f.dirz.data); try st.save(aa, f.dirz.outz, built.rows, @intCast(built.prod.len), 1);
try f.exec(f.dirz.dbin, "DROP TABLE pm_sigh; CREATE TABLE pm_sigh(prod_priv TEXT, acct TEXT, thre_iden TEXT, here INTEGER, bund_iden TEXT, time_last INTEGER); INSERT INTO pm_sigh VALUES('pr_p1','a','g1',1,'b1',2),('pr_p1','a','g2',1,'b0',1),('pr_p2','a','u1',1,'b2',3),('pr_p3','a','g1',1,'b3',4);");
try f.exec(f.dirz.dbin, "CREATE TABLE pb_bund_mess(acct TEXT, thre_iden TEXT, mess_iden TEXT, bund_iden TEXT, kind TEXT, time_sent INTEGER, rowi INTEGER, recl INTEGER); INSERT INTO pb_bund_mess VALUES('a','g1','m1','b1','medi',1,1,0),('a','g1','m2','b1','capt',2,2,0),('a','g2','m0','b0','capt',1,1,0),('a','u1','m3','b2','capt',1,3,0);");
try f.exec(f.dirz.dbin, "CREATE TABLE zalo_mess(acct TEXT, thre_iden TEXT, mess_iden TEXT, text TEXT); INSERT INTO zalo_mess VALUES('a','g1','m1','photo'),('a','g1','m2','Kia mới'||char(10)||char(10)||'Thu 600'||char(10)||'Lh 0900000001'),('a','g2','m0','cũ'),('a','u1','m3','Honda đẹp');");
f.conf.desc = .{ .ai_on = true, .raw_tail = "Lh: 0900000002" }; }
fn job(f: *fx.Fx, live: bool, ask: @FieldType(main.Job, "ask")) !main.Sum { return main.run(.{ .allo = f.ar.allocator(), .iozz = tt.io, .conf = f.conf, .dirz = f.dirz, .nich = cfgz.nichGet(f.conf, "cars").?, .live = live, .maxz = 20, .ask = ask }); }
fn path(f: *fx.Fx, name: []const u8) ![]const u8 { return std.fs.path.join(f.ar.allocator(), &.{ f.dirz.rawz, name }); }
fn file(f: *fx.Fx, name: []const u8) ![]const u8 { return std.Io.Dir.cwd().readFileAlloc(tt.io, try path(f, name), f.ar.allocator(), .limited(65536)); }
test "dry-run writes nothing; live writes one line per car; a sold car is left out; an edited file is never overwritten" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try ready(&f);
const dry = try job(&f, false, mute); try eq(@as(usize, 2), dry.cars); try eq(@as(usize, 2), dry.todo); try eq(false, f.has(f.dirz.rawz));
const bad = try job(&f, true, mute); try eq(@as(usize, 2), bad.fail); try eq(false, f.has(f.dirz.rawz));
const got = try job(&f, true, none); try eq(@as(usize, 2), got.made); try tt.expectEqualStrings("Kia mới, Thu 600, Lh: 0900000002", try file(&f, "cars_AAAA_AAAA.txt"));
try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = try path(&f, "cars_AAAA_AAAA.txt"), .data = "mine" });
const two = try job(&f, true, none); try eq(@as(usize, 2), two.have); try eq(@as(usize, 0), two.todo); try tt.expectEqualStrings("mine", try file(&f, "cars_AAAA_AAAA.txt")); }
test "no closing part = refused" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try ready(&f); f.conf.desc.raw_tail = ""; try tt.expectError(error.NoTail, job(&f, false, none)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
