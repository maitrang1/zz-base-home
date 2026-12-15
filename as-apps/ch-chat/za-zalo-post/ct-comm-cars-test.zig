// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for cars: switch-on, album then text once, waiting, holds, retries
// Flo: tmp data root with fake pool DBs and a fake Zalo tool > run the built exe > read calls
// I/O: fixed inputs (tests) > pass or fail
// Run: zig build test -Dfile=ct-comm-cars-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const T = std.testing; const sqli = @import("st-post-sqli.zig");
const WIN = builtin.os.tag == .windows; const EXE = "zig-out/bin/za-zalo-post" ++ if (WIN) ".exe" else ""; const SHEL = if (WIN) "cmd.exe" else "sh";
const OWN = "data/pn-part-data/a000/b000/c000/pa_test1/APPs-zzOWN.com"; const POOL = "data/pn-part-data/a000/b000/c000/pa_test2/APPs-zzOWN.com/op-oper";
const Rig = struct { tmpz: std.testing.TmpDir, aren: std.heap.ArenaAllocator, root: []const u8 = "",
fn up(self: *Rig) !void { self.tmpz = T.tmpDir(.{}); self.aren = std.heap.ArenaAllocator.init(T.allocator); self.root = try std.fmt.allocPrint(self.aren.allocator(), ".zig-cache/tmp/{s}", .{self.tmpz.sub_path});
for ([_][]const u8{ OWN ++ "/op-oper/pp-prod-part/data/raw-cars", POOL ++ "/pd-prod-data/data", POOL ++ "/mb-medi-bund/data/cars" }) |dir| try self.tmpz.dir.createDirPath(T.io, dir);
try self.exec(POOL ++ "/pd-prod-data/data/pd-prod-data-cars.db", "CREATE TABLE pm_prod(prod_priv TEXT, prod_publ TEXT);CREATE TABLE pm_sigh(bund_iden TEXT, prod_priv TEXT, time_last INTEGER);");
try self.exec(POOL ++ "/mb-medi-bund/data/mb-medi-bund-cars.db", "CREATE TABLE medi(bund_iden TEXT, kind TEXT, memb INTEGER, stat TEXT, file TEXT, time_sent INTEGER, mess_iden TEXT, seqn INTEGER, time_dele INTEGER);"); }
fn down(self: *Rig) void { self.aren.deinit(); self.tmpz.cleanup(); }
fn put(self: *Rig, name: []const u8, data: []const u8) !void { try self.tmpz.dir.writeFile(T.io, .{ .sub_path = name, .data = data }); }
fn path(self: *Rig, name: []const u8) ![]const u8 { return std.fmt.allocPrint(self.aren.allocator(), "{s}/{s}", .{ self.root, name }); }
fn exec(self: *Rig, db: []const u8, sql: []const u8) !void { const alo = self.aren.allocator(); var dbzz = try sqli.Dbzz.open(try alo.dupeSentinel(u8, try self.path(db), 0), false, 1000, "OFF"); defer dbzz.close(); try dbzz.exec(try alo.dupeSentinel(u8, sql, 0)); }
// one car: its text file, its bundle and `num` photos in the given state
fn car(self: *Rig, code: []const u8, num: u32, stat: []const u8) !void { const alo = self.aren.allocator(); try self.put(try std.fmt.allocPrint(alo, OWN ++ "/op-oper/pp-prod-part/data/raw-cars/{s}.txt", .{code}), try std.fmt.allocPrint(alo, "text of {s}", .{code}));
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
test "switch-on marks old cars; a new car goes once: every photo in one album call, then the text" { var rig: Rig = undefined; try rig.up(); defer rig.down(); try rig.conf(0); try rig.car("cars_old", 2, "done");
const dry = try rig.run(&.{}); try has(dry.stdout, "switch-on: 1 cars"); try T.expectError(error.FileNotFound, rig.tmpz.dir.statFile(T.io, OWN ++ "/ch-chat/za-zalo-post/st-cars-sent.db", .{}));
const on = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 0), rcOf(on)); try T.expectEqualStrings("", try rig.calls());
try rig.car("cars_new", 12, "done"); const live = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 0), rcOf(live)); try has(live.stdout, "\"state\":\"sent\""); try has(live.stdout, "\"photos\":12");
const calls = try rig.calls(); try T.expectEqual(@as(usize, 2), std.mem.count(u8, calls, "\n")); try T.expectEqual(@as(usize, 12), std.mem.count(u8, calls, "zp-")); try has(calls, "album"); try has(calls, "text of cars_new"); try T.expect(std.mem.find(u8, calls, "album").? < std.mem.find(u8, calls, "send").?);
const next = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 0), rcOf(next)); try T.expectEqualStrings(calls, try rig.calls()); }
test "unsaved photos wait, a .check.txt is left alone, --code sends an old car on purpose" { var rig: Rig = undefined; try rig.up(); defer rig.down(); try rig.conf(0); try rig.car("cars_old", 1, "done"); _ = try rig.run(&.{"--live"});
try rig.car("cars_wait", 2, "new"); try rig.put(OWN ++ "/op-oper/pp-prod-part/data/raw-cars/cars_addr.check.txt", "has an address"); const res = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 0), rcOf(res)); try has(res.stdout, "\"waiting\":1"); try T.expectEqualStrings("", try rig.calls());
const one = try rig.run(&.{ "--code", "cars_old", "--live" }); try T.expectEqual(@as(u8, 0), rcOf(one)); try has(try rig.calls(), "text of cars_old"); const twic = try rig.run(&.{ "--code", "cars_old", "--live" }); try T.expectEqual(@as(u8, 3), rcOf(twic)); }
test "a cap or block is tried again; an unconfirmed album holds all automatic sending" { var rig: Rig = undefined; try rig.up(); defer rig.down(); try rig.conf(4); _ = try rig.run(&.{"--live"}); try rig.car("cars_aa", 1, "done");
const block = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 4), rcOf(block)); try rig.conf(1); const bad = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 1), rcOf(bad)); try has(bad.stdout, "--code cars_aa --again");
try rig.conf(0); const before = try rig.calls(); const held = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 4), rcOf(held)); try has(held.stdout, "held: cars_aa"); try T.expectEqualStrings(before, try rig.calls());
const fix = try rig.run(&.{ "--code", "cars_aa", "--again", "--live" }); try T.expectEqual(@as(u8, 0), rcOf(fix)); try has(fix.stdout, "\"state\":\"sent\""); }
test "a joined DB without its tables, or no joined DB, fails and sends nothing" { var rig: Rig = undefined; try rig.up(); defer rig.down(); try rig.conf(0); _ = try rig.run(&.{"--live"}); try rig.car("cars_aa", 1, "done");
try rig.exec(POOL ++ "/pd-prod-data/data/pd-prod-data-cars.db", "DROP TABLE pm_sigh;"); const table = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 1), rcOf(table)); try has(table.stderr, "car data not readable");
try rig.tmpz.dir.deleteFile(T.io, POOL ++ "/pd-prod-data/data/pd-prod-data-cars.db"); const file = try rig.run(&.{"--live"}); try T.expectEqual(@as(u8, 1), rcOf(file)); try T.expectEqualStrings("", try rig.calls()); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
