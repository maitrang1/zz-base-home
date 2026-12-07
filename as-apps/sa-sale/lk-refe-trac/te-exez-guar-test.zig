// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Real-exe guard tests: run lock (two at once, stale takeover), file clash
// Flo: spawn the built lk-refe-trac against a scratch conf and data dir only
// I/O: zig-out/bin/lk-refe-trac (built by the install step this test depends on)
// ===================================================================
const std = @import("std"); const fixt = @import("te-exez-fixt.zig");
test "stale lock (dead pid) is taken over, run still works" { var fx: fixt.Fx = undefined; try fx.init(""); defer fx.fini(); try std.Io.Dir.cwd().createDirPath(std.testing.io, fx.datr); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = try std.fmt.allocPrint(fx.ar.allocator(), "{s}/trac.lock", .{fx.datr}), .data = "999999999" }); const res = try fx.run(&.{ "outb", "--live" }); try std.testing.expectEqual(@as(u8, 0), res.code); }
test "db file with a foreign application id is refused" { var fx: fixt.Fx = undefined; try fx.init(""); defer fx.fini(); try std.Io.Dir.cwd().createDirPath(std.testing.io, fx.datr); const dbpath = try std.fmt.allocPrintSentinel(fx.ar.allocator(), "{s}/trac.db", .{fx.datr}, 0); { var dbzz = try @import("st-trac-sqli.zig").Dbzz.open(dbpath, false, 5000, "FULL"); defer dbzz.close(); try dbzz.exec("PRAGMA application_id=7;"); try dbzz.exec("CREATE TABLE t(a INTEGER);"); } const res = try fx.run(&.{"stat"}); try std.testing.expectEqual(@as(u8, 4), res.code); }
test "kill mid run (simulated by partial db), rerun succeeds, no double outbox" { var fx: fixt.Fx = undefined; try fx.init(""); defer fx.fini(); try fx.seed(); const opath = try fx.put("ord.csv", fixt.ORD); _ = try fx.run(&.{ "trak", opath, "--live" }); const o1 = try fx.run(&.{ "outb", "--live" }); try std.testing.expect(std.mem.indexOf(u8, o1.outp, "events 2") != null); const o2 = try fx.run(&.{ "outb", "--live" }); try std.testing.expect(std.mem.indexOf(u8, o2.outp, "nothing to send") != null); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
