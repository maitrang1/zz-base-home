// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Exe tests in http mode against the loopback mock
// Flo: dry-run makes no call > live: robots once, honest agent, ok + diff + refused host > history gets the checked rows
// I/O: built exe + te-mock-serv.zig + te-fixt-exez.zig; never a real site
// Run: zig build test -Dfile=te-exez-http-test.zig
// ===================================================================
const std = @import("std"); const fixt = @import("te-fixt-exez.zig"); const mock = @import("te-mock-serv.zig"); const Fx = fixt.Fx;
test "http: dry-run calls nothing; live checks politely and stops on a refusal" { var mk: mock.Mock = undefined; try mk.sta2(std.testing.io); defer mk.halt(); var fx: Fx = undefined; try fx.init(",\"fetc_pick_main\":\"http\",\"pace_medi_mill\":1000,\"pace_mill_minz\":1000,\"pace_mill_maxz\":1000,\"time_secs\":3"); defer fx.fini(); var buf: [64]u8 = undefined; const root = mk.urlOf(&buf); const aa = fx.ar.allocator();
try fx.put("cites.json", try std.fmt.allocPrint(aa, "{{\"nap_list\":[{{\"loca\":\"q3\",\"name\":\"Pho Hoa Pasteur\",\"addr\":\"260C Pasteur, Quan 3\",\"phon\":\"028 3829 7943\"}}],\"cite_list\":[{{\"loca\":\"q3\",\"site\":\"good\",\"urlz\":\"{s}/ok\"}},{{\"loca\":\"q3\",\"site\":\"diff\",\"urlz\":\"{s}/diff\"}},{{\"loca\":\"q3\",\"site\":\"deny\",\"urlz\":\"{s}/deny\"}},{{\"loca\":\"q3\",\"site\":\"late\",\"urlz\":\"{s}/ok\"}}]}}", .{ root, root, root, root }));
const dry = try fx.run(&.{"audit"}); try std.testing.expectEqual(@as(u8, 0), dry.code); try std.testing.expectEqual(@as(u32, 0), mk.hits); try std.testing.expect(std.mem.indexOf(u8, dry.outp, "skip 4") != null);
const live = try fx.run(&.{ "audit", "--live", "--json" }); try std.testing.expectEqual(@as(u8, 4), live.code); const docz = try fx.json(live.outp); const taly = docz.object.get("tally").?.object; try std.testing.expectEqual(@as(i64, 1), taly.get("ok").?.integer); try std.testing.expectEqual(@as(i64, 1), taly.get("diff").?.integer); try std.testing.expectEqual(@as(i64, 1), taly.get("blok").?.integer); try std.testing.expectEqual(@as(i64, 1), taly.get("skip").?.integer); try std.testing.expectEqual(@as(u32, 1), mk.robs); try std.testing.expectEqual(@as(u32, 4), mk.hits); try std.testing.expect(std.mem.startsWith(u8, mk.uagt, "Mozilla/5.0 (compatible; nc-cita-audi/")); try std.testing.expectEqual(@as(usize, 3), Fx.lines(fx.read("audit.ndj"))); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
