// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Contract tests on the built exe: the full hand/take/done/back lifecycle, list/show, outbox paging
// Flo: scratch conf + scratch data dir > run the exe through a full ticket life > assert state, list, show, outbox
// I/O: spawns zig-out/bin/hf-huma-queu on scratch dirs only; never the live data dir
// Run: zig build test -Dfile=te-exez-hand-test.zig (builds and installs the exe first)
// ===================================================================
const std = @import("std"); const fixt = @import("te-exez-fixt.zig"); const Fx = fixt.Fx; const has = fixt.has; const T0 = fixt.T0; const M: i64 = 60000;
const eq = std.testing.expectEqual;
test "full lifecycle: hand opens, take claims, done resolves, a new hand reopens, back returns it" { var fx: Fx = undefined; try fx.init(""); defer fx.fini();
const one = try fx.hand("msgr", "c1", "hand", "e1", &.{ "--reason", "angry", "--ctx", "in,in,in" }, T0); try eq(@as(u8, 0), one.code); try std.testing.expect(has(one.outp, "recorded")); try std.testing.expect(has(one.outp, "state open"));
try eq(@as(u8, 2), (try fx.hand("msgr", "c1", "hand", "e2", &.{}, T0 + M)).code);
const two = try fx.hand("msgr", "c1", "take", "e3", &.{ "--owner", "ana" }, T0 + M); try eq(@as(u8, 0), two.code); try std.testing.expect(has(two.outp, "state take"));
const show1 = try fx.run(&.{ "show", "--chan", "msgr", "--cid", "c1", "--json" }); const doc1 = try fx.json(show1.outp); try std.testing.expectEqualStrings("take", doc1.object.get("stat").?.string); try std.testing.expectEqualStrings("ana", doc1.object.get("owner").?.string); try std.testing.expectEqualStrings("angry", doc1.object.get("reason").?.string); try std.testing.expectEqualStrings("in,in,in", doc1.object.get("ctx").?.string); try std.testing.expectEqualStrings("c1", doc1.object.get("cid").?.string);
const done1 = try fx.hand("msgr", "c1", "done", "e4", &.{ "--owner", "ana" }, T0 + 2 * M); try eq(@as(u8, 0), done1.code); try std.testing.expect(has(done1.outp, "state done"));
const five = try fx.hand("msgr", "c1", "hand", "e5", &.{ "--reason", "again" }, T0 + 3 * M); try eq(@as(u8, 0), five.code); try std.testing.expect(has(five.outp, "state open"));
const back1 = try fx.hand("msgr", "c1", "back", "e6", &.{}, T0 + 4 * M); try eq(@as(u8, 0), back1.code); try std.testing.expect(has(back1.outp, "state none"));
const show2 = try fx.run(&.{ "show", "--chan", "msgr", "--cid", "c1", "--json" }); const doc2 = try fx.json(show2.outp); try std.testing.expectEqualStrings("none", doc2.object.get("stat").?.string); }
test "list: queue by state, oldest first, channel and owner filter; show of an unknown chat is state none; a bad channel is exit 2" { var fx: Fx = undefined; try fx.init(""); defer fx.fini(); try fx.seed();
const opens = try fx.run(&.{ "list", "--kind", "open", "--json" }); const odoc = try fx.json(opens.outp); const olst = odoc.object.get("data").?.array; try eq(@as(usize, 2), olst.items.len); try std.testing.expectEqualStrings("msgr", olst.items[0].object.get("chan").?.string);
const mine = try fx.run(&.{ "list", "--kind", "take", "--owner", "ana", "--json" }); const mdoc = try fx.json(mine.outp); try eq(@as(usize, 1), mdoc.object.get("data").?.array.items.len);
const nown = try fx.run(&.{ "show", "--chan", "msgr", "--cid", "no-such-chat", "--json" }); try eq(@as(u8, 0), nown.code); try std.testing.expectEqualStrings("none", (try fx.json(nown.outp)).object.get("stat").?.string); try eq(@as(u8, 2), (try fx.run(&.{ "show", "--chan", "messenger", "--cid", "c1" })).code); try eq(@as(u8, 2), (try fx.run(&.{ "list", "--chan", "messenger" })).code);
const dryz = try fx.run(&.{ "hand", "--chan", "zalo", "--cid", "u-55", "--kind", "hand", "--evid", "d1", "--reason", "late", "--ctx", "order:7781", "--json" }); try eq(@as(u8, 0), dryz.code); const ddoc = try fx.json(dryz.outp); try std.testing.expectEqualStrings("open", ddoc.object.get("stat").?.string); try std.testing.expectEqualStrings("order:7781", ddoc.object.get("ctx").?.string); try std.testing.expectEqualStrings("dry-run", ddoc.object.get("mode").?.string); const aftr = try fx.run(&.{ "show", "--chan", "zalo", "--cid", "u-55", "--json" }); try std.testing.expectEqualStrings("none", (try fx.json(aftr.outp)).object.get("stat").?.string); }
test "outbox: one row per transition, cursor paging in order" { var fx: Fx = undefined; try fx.init(""); defer fx.fini(); try fx.seed();
const page1 = try fx.run(&.{ "outb", "--after", "0", "--limit", "2", "--json" }); const doc1 = try fx.json(page1.outp); try eq(@as(usize, 2), doc1.object.get("items").?.array.items.len); const nex1 = doc1.object.get("next").?.integer;
const page2 = try fx.run(&.{ "outb", "--after", try fx.ms(nex1), "--json" }); const doc2 = try fx.json(page2.outp); try eq(@as(usize, 2), doc2.object.get("items").?.array.items.len); try std.testing.expectEqualStrings("take", doc2.object.get("items").?.array.items[1].object.get("stat").?.string); try std.testing.expectEqualStrings("ana", doc2.object.get("items").?.array.items[1].object.get("owner").?.string); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
