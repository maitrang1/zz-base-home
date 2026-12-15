// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for cars: best-ranked ready car first, album then text once, waiting, holds, retries
// Flo: tmp data root with fake pool DBs and a fake Zalo tool > run the built exe > read calls
// I/O: fixed inputs (tests) > pass or fail
// Run: zig build test -Dfile=ct-comm-cars-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const T = std.testing; const sqli = @import("st-post-sqli.zig");
const WIN = builtin.os.tag == .windows; const EXE = "zig-out/bin/za-zalo-post" ++ if (WIN) ".exe" else ""; const SHEL = if (WIN) "cmd.exe" else "sh";
const OWN = "data/pn-part-data/a000/b000/c000/pa_test1/APPs-zzOWN.com"; const POOL = "data/pn-part-data/a000/b000/c000/pa_test2/APPs-zzOWN.com/op-oper";
const DBIN = POOL ++ "/pd-prod-data/data/pd-prod-data-cars.db";
const Rig = struct { tmpz: std.testing.TmpDir, aren: std.heap.ArenaAllocator, root: []const u8 = "", nxt: u32 = 0,
fn up(self: *Rig) !void { self.nxt = 0; self.tmpz = T.tmpDir(.{}); self.aren = std.heap.ArenaAllocator.init(T.allocator); self.root = try std.fmt.allocPrint(self.aren.allocator(), ".zig-cache/tmp/{s}", .{self.tmpz.sub_path});
for ([_][]const u8{ OWN ++ "/op-oper", POOL ++ "/pd-prod-data/data", POOL ++ "/mb-medi-bund/data/cars" }) |dir| try self.tmpz.dir.createDirPath(T.io, dir);
try self.exec(POOL ++ "/pd-prod-data/data/pd-prod-data-cars.db", "CREATE TABLE pm_prod(prod_priv TEXT, prod_publ TEXT);CREATE TABLE pm_sigh(bund_iden TEXT, prod_priv TEXT, time_last INTEGER);CREATE TABLE sale_fina(prod_publ TEXT, rank INTEGER, redy INTEGER, titl TEXT, capt TEXT);");
try self.exec(POOL ++ "/mb-medi-bund/data/mb-medi-bund-cars.db", "CREATE TABLE medi(bund_iden TEXT, kind TEXT, memb INTEGER, stat TEXT, file TEXT, time_sent INTEGER, mess_iden TEXT, seqn INTEGER, time_dele INTEGER);"); }
fn down(self: *Rig) void { self.aren.deinit(); self.tmpz.cleanup(); }
fn put(self: *Rig, name: []const u8, data: []const u8) !void { try self.tmpz.dir.writeFile(T.io, .{ .sub_path = name, .data = data }); }
fn path(self: *Rig, name: []const u8) ![]const u8 { return std.fmt.allocPrint(self.aren.allocator(), "{s}/{s}", .{ self.root, name }); }
fn exec(self: *Rig, db: []const u8, sql: []const u8) !void { const alo = self.aren.allocator(); var dbzz = try sqli.Dbzz.open(try alo.dupeSentinel(u8, try self.path(db), 0), false, 1000, "OFF"); defer dbzz.close(); try dbzz.exec(try alo.dupeSentinel(u8, sql, 0)); }
fn flag(self: *Rig, code: []const u8, rank: u32, redy: u32) !void { try self.exec(DBIN, try std.fmt.allocPrint(self.aren.allocator(), "UPDATE sale_fina SET rank={d}, redy={d} WHERE prod_publ='{s}';", .{ rank, redy, code })); }
// one ready car (rank = order made): its caption, its bundle and `num` photos in the given state
fn car(self: *Rig, code: []const u8, num: u32, stat: []const u8) !void { const alo = self.aren.allocator(); self.nxt += 1; try self.exec(DBIN, try std.fmt.allocPrint(alo, "INSERT INTO sale_fina VALUES('{s}',{d},1,'title of {s}','text of {s}');", .{ code, self.nxt, code, code }));
try self.exec(POOL ++ "/pd-prod-data/data/pd-prod-data-cars.db", try std.fmt.allocPrint(alo, "INSERT INTO pm_prod VALUES('pr_{s}','{s}');INSERT INTO pm_sigh VALUES('bu_{s}','pr_{s}',1);", .{ code, code, code, code }));
var idx: u32 = 0; while (idx < num) : (idx += 1) { const file = try std.fmt.allocPrint(alo, "cars/{s}-{d}.jpg", .{ code, idx }); if (std.mem.eql(u8, stat, "done")) try self.put(try std.fmt.allocPrint(alo, POOL ++ "/mb-medi-bund/data/{s}", .{file}), file);
try self.exec(POOL ++ "/mb-medi-bund/data/mb-medi-bund-cars.db", try std.fmt.allocPrint(alo, "INSERT INTO medi VALUES('bu_{s}','phot',1,'{s}','{s}',1,'m1',{d},0);", .{ code, stat, if (std.mem.eql(u8, stat, "done")) file else "", idx })); } }
fn conf(self: *Rig, rcod: u8) !void { const alo = self.aren.allocator(); try self.put(if (WIN) "fake.cmd" else "fake.sh", try std.fmt.allocPrint(alo, if (WIN) "@echo skip:0\r\n@echo %*>>\"%~dp0calls.txt\"\r\n@exit /b {d}\r\n" else "echo skip:0\necho \"$@\" >>\"$(dirname \"$0\")/calls.txt\"\nexit {d}\n", .{rcod}));
const fake = try self.path(if (WIN) "fake.cmd" else "fake.sh"); if (WIN) std.mem.replaceScalar(u8, @constCast(fake), '/', '\\'); const pre: []const u8 = if (WIN) "\"/c\"," else ""; const quo = try std.json.Stringify.valueAlloc(alo, fake, .{});
try self.put("conf.json", try std.fmt.allocPrint(alo, "{{\"data_dirz_wind\":\"{s}/data\",\"data_dirz_unix\":\"{s}/data\",\"zalo_data_wind\":\"{s}/za\",\"zalo_data_unix\":\"{s}/za\",\"part_list\":[{{\"part_iden\":\"pa_test1\",\"part_fold\":\"a000/b000/c000\",\"cars_pool_iden\":\"pa_test2\",\"cars_pool_fold\":\"a000/b000/c000\"}}],\"zalo_exec\":\"{s}\",\"send_argz\":[{s}{s},\"send\",\"{{name}}\",\"{{text}}\"],\"album_argz\":[{s}{s},\"album\",\"{{name}}\"],\"file_argz\":[{s}{s},\"{{name}}\",\"{{file}}\"],\"agai_argz\":[],\"chek_exec\":\"\",\"hour_open\":0,\"hour_shut\":24}}", .{ self.root, self.root, self.root, self.root, SHEL, pre, quo, pre, quo, pre, quo })); }
fn run(self: *Rig, more: []const []const u8) !std.process.RunResult { const alo = self.aren.allocator(); var argv: std.ArrayList([]const u8) = .empty; try argv.appendSlice(alo, &.{ EXE, "--conf", try self.path("conf.json"), "cars", "--part", "pa_test1", "--json" }); try argv.appendSlice(alo, more); return std.process.run(alo, T.io, .{ .argv = argv.items }); }
fn calls(self: *Rig) ![]const u8 { return self.tmpz.dir.readFileAlloc(T.io, "calls.txt", self.aren.allocator(), .limited(65536)) catch ""; } };
fn rcOf(res: std.process.RunResult) u8 { return switch (res.term) { .exited => |val| @intCast(val), else => 255 }; }
fn has(text: []const u8, word: []const u8) !void { if (std.mem.find(u8, text, word) == null) { std.debug.print("want {s} in: {s}\n", .{ word, text }); return error.TestUnexpectedResult; } }
test "the best-ranked ready car goes first, once: every photo in one album call, then the text" { var rig: Rig = undefined; try rig.up(); defer rig.down(); try rig.conf(0); try rig.car("cars_aa", 2, "done"); try rig.car("cars_bb", 12, "done"); try rig.flag("cars_aa", 5, 1); try rig.flag("cars_bb", 1, 1);
const dry = try rig.run(&.{}); try T.expectEqual(@as(u8, 0), rcOf(dry)); try has(dry.stdout, "\"code\":\"cars_bb\""); try T.expectError(error.FileNotFound, rig.tmpz.dir.statFile(T.io, OWN ++ "/ch-chat/za-zalo-post/st-cars-sent.db", .{})); try T.expectEqualStrings("", try rig.calls());
const live = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 0), rcOf(live)); try has(live.stdout, "\"state\":\"sent\""); try has(live.stdout, "\"photos\":12");
const calls = try rig.calls(); try T.expectEqual(@as(usize, 2), std.mem.count(u8, calls, "\n")); try T.expectEqual(@as(usize, 12), std.mem.count(u8, calls, "zp-")); try has(calls, "album"); try has(calls, "text of cars_bb"); try T.expect(std.mem.find(u8, calls, "album").? < std.mem.find(u8, calls, "send").?);
const next = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 0), rcOf(next)); try has(next.stdout, "\"code\":\"cars_aa\""); try has(try rig.calls(), "text of cars_aa");
const after = try rig.calls(); const none = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 0), rcOf(none)); try has(none.stdout, "\"code\":\"\""); try T.expectEqualStrings(after, try rig.calls()); }
test "a not-ready car or a car outside the sale list is never sent by itself; no ready flag in the joined DB holds" { var rig: Rig = undefined; try rig.up(); defer rig.down(); try rig.conf(0); try rig.car("cars_aa", 1, "done");
try rig.exec(DBIN, "DROP TABLE sale_fina;CREATE TABLE sale_fina(prod_publ TEXT, rank INTEGER);"); const old = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 4), rcOf(old)); try has(old.stdout, "no ready flag"); try T.expectEqualStrings("", try rig.calls());
try rig.exec(DBIN, "DROP TABLE sale_fina;CREATE TABLE sale_fina(prod_publ TEXT, rank INTEGER, redy INTEGER, titl TEXT, capt TEXT);INSERT INTO sale_fina VALUES('cars_aa',1,0,'t','text of cars_aa');"); const idle = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 0), rcOf(idle)); try T.expectEqualStrings("", try rig.calls());
const gone = try rig.run(&.{ "--code", "cars_gone", "--live" }); try T.expectEqual(@as(u8, 3), rcOf(gone)); try has(gone.stdout, "no car with that code"); try T.expectEqualStrings("", try rig.calls());
try rig.flag("cars_aa", 1, 1); const live = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 0), rcOf(live)); try has(try rig.calls(), "text of cars_aa"); }
test "unsaved photos wait, a car with no text is skipped and counted, --code sends a not-ready car on purpose" { var rig: Rig = undefined; try rig.up(); defer rig.down(); try rig.conf(0); try rig.car("cars_old", 1, "done"); try rig.flag("cars_old", 9, 0);
try rig.car("cars_wait", 2, "new"); try rig.exec(DBIN, "INSERT INTO sale_fina VALUES('cars_bare',3,1,'','');"); const res = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 0), rcOf(res)); try has(res.stdout, "\"waiting\":1"); try has(res.stdout, "\"bare\":1"); try T.expectEqualStrings("", try rig.calls());
const nope = try rig.run(&.{ "--code", "cars_bare", "--live" }); try T.expectEqual(@as(u8, 3), rcOf(nope)); try has(nope.stdout, "no usable text"); try T.expectEqualStrings("", try rig.calls());
const one = try rig.run(&.{ "--code", "cars_old", "--live" }); try T.expectEqual(@as(u8, 0), rcOf(one)); try has(try rig.calls(), "text of cars_old"); const twic = try rig.run(&.{ "--code", "cars_old", "--live" }); try T.expectEqual(@as(u8, 3), rcOf(twic)); }
test "the title is sent when the caption is empty" { var rig: Rig = undefined; try rig.up(); defer rig.down(); try rig.conf(0); try rig.car("cars_aa", 1, "done"); try rig.exec(DBIN, "UPDATE sale_fina SET capt='';"); const res = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 0), rcOf(res)); try has(try rig.calls(), "title of cars_aa"); }
test "a cap or block is tried again; an unconfirmed album holds all automatic sending" { var rig: Rig = undefined; try rig.up(); defer rig.down(); try rig.conf(4); try rig.car("cars_aa", 1, "done");
const block = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 4), rcOf(block)); try rig.conf(1); const bad = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 1), rcOf(bad)); try has(bad.stdout, "--code cars_aa --again");
try rig.conf(0); const before = try rig.calls(); const held = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 4), rcOf(held)); try has(held.stdout, "held: cars_aa"); try T.expectEqualStrings(before, try rig.calls());
const fix = try rig.run(&.{ "--code", "cars_aa", "--again", "--live" }); try T.expectEqual(@as(u8, 0), rcOf(fix)); try has(fix.stdout, "\"state\":\"sent\""); }
test "a joined DB without its tables, or no joined DB, fails and sends nothing" { var rig: Rig = undefined; try rig.up(); defer rig.down(); try rig.conf(0); try rig.car("cars_aa", 1, "done");
try rig.exec(POOL ++ "/pd-prod-data/data/pd-prod-data-cars.db", "DROP TABLE pm_sigh;"); const table = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 1), rcOf(table)); try has(table.stderr, "car data not readable");
try rig.tmpz.dir.deleteFile(T.io, POOL ++ "/pd-prod-data/data/pd-prod-data-cars.db"); const file = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 1), rcOf(file)); try T.expectEqualStrings("", try rig.calls()); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
