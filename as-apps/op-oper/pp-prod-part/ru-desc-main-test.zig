// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests of the desc run over fake DBs with a fake AI: dry-run, live, cap, unchanged, refused and silent answers, versions, text file
// Flo: fixture > fake sale copy > run > asserts on counts, DB rows, file
// I/O: scratch folder only; no real AI, no real data
// Run: zig build test -Dfile=ru-desc-main-test.zig
// ===================================================================
const std = @import("std"); const fx = @import("te-part-fixt.zig"); const main = @import("ru-desc-main.zig"); const st = @import("st-part-sqli.zig"); const cfgz = @import("cf-conf-load.zig");
const tt = std.testing; const eq = tt.expectEqual;
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
fn good(allo: std.mem.Allocator, _: std.Io, _: cfgz.Smar, _: []const u8, prom: []const u8) anyerror![]const u8 { const num: []const u8 = if (has(prom, "600.000")) "600.000" else "700.000"; return std.fmt.allocPrint(allo, "{{\"title\":\"Xe đẹp 2020\",\"desc\":\"Bản viết lại, {s} km.\"}}", .{num}); }
fn liar(_: std.mem.Allocator, _: std.Io, _: cfgz.Smar, _: []const u8, _: []const u8) anyerror![]const u8 { return "{\"title\":\"Xe 2020\",\"desc\":\"Giá 1 đồng.\"}"; }
fn mute(_: std.mem.Allocator, _: std.Io, _: cfgz.Smar, _: []const u8, _: []const u8) anyerror![]const u8 { return error.AiFail; }
fn ready(f: *fx.Fx) !void { try f.seed(); const built = try f.build(); const aa = f.ar.allocator(); try std.Io.Dir.cwd().createDirPath(tt.io, f.dirz.data); try st.save(aa, f.dirz.outz, built.rows, @intCast(built.prod.len), 1); try f.copies(); f.conf.desc = .{ .ai_on = true, .contact = "Zalo: 0911" }; }
fn job(f: *fx.Fx, live: bool, maxz: usize, ask: @FieldType(main.Job, "ask")) !main.Sum { return main.run(.{ .allo = f.ar.allocator(), .iozz = tt.io, .conf = f.conf, .dirz = f.dirz, .nich = cfgz.nichGet(f.conf, "cars").?, .live = live, .maxz = maxz, .nowz = 2, .ask = ask }); }
fn file(f: *fx.Fx) ![]const u8 { return std.Io.Dir.cwd().readFileAlloc(tt.io, f.dirz.txtz, f.ar.allocator(), .limited(65536)); }
test "dry-run counts only; live rewrites up to the cap; unchanged is skipped; a new tone makes version 2" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try ready(&f);
const dr = try job(&f, false, 20, mute); try eq(@as(usize, 3), dr.cars); try eq(@as(usize, 2), dr.todo); try eq(@as(usize, 1), dr.none); try eq(false, f.has(f.dirz.txtz));
const one = try job(&f, true, 1, good); try eq(@as(usize, 1), one.made); try eq(@as(usize, 1), one.left); const two = try job(&f, true, 20, good); try eq(@as(usize, 1), two.made); try eq(@as(usize, 1), two.same);
const text = try file(&f); try tt.expect(has(text, "Xe đẹp 2020") and has(text, "Bản viết lại") and has(text, "Sale: 600 triệu - Zalo: 0911 - Code: cars_AAAA_AAAA.") and !has(text, "0900") and !has(text, "700 triệu"));
f.conf.desc.tone = "vui"; const three = try job(&f, true, 20, good); try eq(@as(usize, 2), three.made); const rows = try st.copyList(f.ar.allocator(), f.dirz.outz); try eq(@as(usize, 2), rows.len); try eq(@as(i64, 2), rows[0].vers); }
test "refused answer keeps the source wording; silent AI saves nothing; AI off never asks" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try ready(&f);
const off = try job(&f, true, 20, mute); try eq(@as(usize, 2), off.fail); try eq(@as(usize, 0), (try st.copyList(f.ar.allocator(), f.dirz.outz)).len);
const bad = try job(&f, true, 20, liar); try eq(@as(usize, 2), bad.orig); try tt.expect(has(try file(&f), "Nguồn một") and !has(try file(&f), "Giá 1 đồng"));
f.conf.desc.ai_on = false; const code = try job(&f, true, 20, mute); try eq(@as(usize, 2), code.orig); try eq(@as(usize, 0), code.fail); }
test "the text file drops a sold car and a car whose old text is waiting for a rewrite" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try ready(&f); _ = try job(&f, true, 20, good);
try f.exec(f.dirz.dbin, "DELETE FROM desc_copy WHERE prod_priv='pr_p2';"); _ = try job(&f, true, 20, good); try tt.expect(has(try file(&f), "cars_AAAA_AAAA") and !has(try file(&f), "cars_BBBB_BBBB"));
try f.exec(f.dirz.dbin, "UPDATE desc_copy SET capt=replace(capt,'600 triệu','550 triệu');"); const wait = try job(&f, true, 20, mute); try eq(@as(usize, 1), wait.fail); try eq(false, has(try file(&f), "cars_AAAA_AAAA")); }
test "blan and cont off: rewritten, no blank line in the text file, no contact needed" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try ready(&f); _ = try job(&f, true, 20, good); f.conf.desc.blan = false; f.conf.desc.cont = false; f.conf.desc.contact = ""; try eq(@as(usize, 2), (try job(&f, true, 20, good)).todo); const text = try std.Io.Dir.cwd().readFileAlloc(tt.io, f.dirz.txtz, f.ar.allocator(), .limited(65536)); try tt.expect(std.mem.indexOf(u8, text, "\n\n") == null and std.mem.indexOf(u8, text, "Code: ") == null and text.len > 0); }
test "no contact = skipped; no sale copy table = blocked" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try ready(&f); f.conf.desc.contact = ""; try tt.expectError(error.NoCont, job(&f, true, 20, good)); f.conf.desc.contact = "Zalo: 0911"; f.conf.desc.chan = "none"; try eq(@as(usize, 0), (try job(&f, false, 20, good)).todo); try f.exec(f.dirz.dbin, "DROP TABLE desc_copy;"); try tt.expectError(error.DataSchema, job(&f, false, 20, good)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
