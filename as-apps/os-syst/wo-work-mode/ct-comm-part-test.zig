// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for data sync: file rules, bundle names, DB snapshot hash, safe writes, command guards
// Flo: pure rules > gzip round trip > real SQLite copies in a scratch folder > busy DB refused > command with no identity
// I/O: scratch dir under .zig-cache/tmp > pass or fail
// Run: zig build test --build-file E:\zz-base-home\as-apps\os-syst\wo-work-mode\build.zig
// ===================================================================
const std = @import("std");
const part = @import("ct-comm-part.zig");
const disk = @import("ru-part-disk.zig");
const farx = @import("ru-part-farz.zig");
const gitz = @import("ru-vaul-gitz.zig");
const tarz = @import("ut-tarz-pack.zig");
const cfgz = @import("cf-conf-load.zig");
const make = @import("te-ctxz-make.zig");
const mock = @import("te-mock-runn.zig");
const exit = @import("ct-exit-code.zig");
const sqlc = struct { pub const Db = opaque {}; pub extern fn sqlite3_open(path: [*:0]const u8, out: *?*Db) c_int; pub extern fn sqlite3_close(db: ?*Db) c_int; pub extern fn sqlite3_exec(db: ?*Db, sql: [*:0]const u8, call: ?*const anyopaque, arg: ?*anyopaque, errz: ?*?[*:0]u8) c_int; };
fn dbOpen(path: [:0]const u8) !?*sqlc.Db { var hand: ?*sqlc.Db = null; if (sqlc.sqlite3_open(path, &hand) != 0) return error.SqliOpen; return hand; }
fn dbRun(hand: ?*sqlc.Db, sql: [:0]const u8) !void { if (sqlc.sqlite3_exec(hand, sql, null, null, null) != 0) return error.SqliExec; }
fn fileGet(allo: std.mem.Allocator, path: []const u8) ?[]u8 { return std.Io.Dir.cwd().readFileAlloc(std.testing.io, path, allo, .limited(1 << 22)) catch null; }
test "only listed folders and endings count, never cache, profile, queue or lock" {
const conf: cfgz.Conf = .{};
const rule: disk.Rule = .{ .incl = conf.part_incl_list, .extn = conf.part_extn_list, .excl = conf.part_excl_list, .maxz = conf.part_file_maxz };
for ([_][]const u8{ "pn-part-data/a000/b000/c000/pa_x/APPs-zzOWN.com/ch-chat/za-zalo-mess/data/consent.txt", "as-apps/da-data/pn-part-dire/data.db", "as-apps/ai-mind/vi-text-clea/te-cars-teen.json" }) |path| try std.testing.expect(disk.wanted(rule, path));
for ([_][]const u8{ "as-apps/ch-chat/za-zalo-webs/acct/main/stat/za-stat.db", "as-apps/da-data/pn-part-dire/data.db-wal", "as-apps/ws-webs/sc-scra-webs/social-in/a.jsonl", "pn-part-data/a000/b000/c000/pa_x/APPs-zzOWN.com/ch-chat/za-zalo-mess/prof/a001/Default/c.json", "as-apps/ch-chat/zl-zalo-mess/stat/lock.txt", "as-apps/op-oper/pt-prod-temp/pt-prod-temp-cars-bak-261208.db", "as-apps/da-data/pn-part-dire/../x.db", "as-apps/da-data/pn-part-dire/zig-cache-x/a.json" }) |path| try std.testing.expect(!disk.wanted(rule, path));
}
test "one bundle per app and per partner, and gzip round trips" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
try std.testing.expectEqualStrings("as-apps/da-data/pn-part-dire", farx.unitOf("as-apps/da-data/pn-part-dire/a000/b000/c000/pa_x.db"));
try std.testing.expectEqualStrings("pn-part-data/a000/b000/c000/pa_x", farx.unitOf("pn-part-data/a000/b000/c000/pa_x/APPs-zzOWN.com/ch-chat/x.txt"));
const many: [9000]u8 = @splat('r');
const text: []const u8 = &many;
const packd = try farx.gzip(allo, text);
try std.testing.expect(packd.len < text.len / 10);
try std.testing.expectEqualStrings(text, try farx.gunzip(allo, packd));
}
test "a delete changes the bundle signature, so it is uploaded" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
const unit = "as-apps/da-data/pn-part-dire";
var full: gitz.Bund = .{ .files = std.StringHashMap(tarz.Entr).init(allo), .tombs = &.{} };
for ([_][]const u8{ unit ++ "/a.txt", unit ++ "/b.txt" }) |path| try full.files.put(path, .{ .path = path, .mtim = 1, .data = "x" });
var less: gitz.Bund = .{ .files = try full.files.clone(), .tombs = &.{} };
_ = less.files.remove(unit ++ "/b.txt");
var tomb = [_]@import("ru-vaul-plan.zig").Tomb{.{ .shaz = try disk.shaOf(allo, "x"), .oldp = unit ++ "/b.txt", .newp = "" }};
less.tombs = &tomb;
try std.testing.expect(!std.mem.eql(u8, (try farx.unitText(allo, &full, unit)).sign, (try farx.unitText(allo, &less, unit)).sign));
}
test "snapshot hash is stable across copies, and a database in use is not overwritten" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const root = try make.homeOf(allo, &tmp);
const tmpd = try std.fs.path.join(allo, &.{ root, "tmp" });
const path = try std.fs.path.joinZ(allo, &.{ root, "a.db" });
const hand = try dbOpen(path);
try dbRun(hand, "PRAGMA journal_mode=WAL;CREATE TABLE t(n);INSERT INTO t VALUES(1);");
const one = try disk.snapRead(allo, std.testing.io, path, tmpd, 1 << 20);
const copy = try std.fs.path.join(allo, &.{ root, "b.db" });
try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = copy, .data = one });
const two = try disk.snapRead(allo, std.testing.io, copy, tmpd, 1 << 20);
try std.testing.expectEqualStrings(try disk.shaOf(allo, one), try disk.shaOf(allo, two));
const trsh = try std.fs.path.join(allo, &.{ root, "trsh" });
const mark = try disk.markOf(allo, std.testing.io, path);
try std.testing.expectEqual(disk.Done.busy, try disk.applyOne(allo, std.testing.io, root, trsh, "a.db", mark, two, true, "_s"));
_ = sqlc.sqlite3_close(hand);
try std.testing.expectEqual(disk.Done.race, try disk.applyOne(allo, std.testing.io, root, trsh, "a.db", null, two, true, "_s"));
try std.testing.expectEqual(disk.Done.done, try disk.applyOne(allo, std.testing.io, root, trsh, "a.db", try disk.markOf(allo, std.testing.io, path), two, true, "_s"));
try std.testing.expect(fileGet(allo, try std.fs.path.join(allo, &.{ trsh, disk.CF.tras, "a.db" })) != null);
}
test "no identity on the device blocks sync, a bad word is a usage error, init dry-run writes nothing" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const ctxz = make.make(allo, &buff.writer, &mck, .{}, try make.homeOf(allo, &tmp), false, false);
try std.testing.expectEqual(exit.Code.bloc, try part.comm(&ctxz, &.{"sync"}));
try std.testing.expectError(exit.Erro.Usag, part.comm(&ctxz, &.{"nope"}));
try std.testing.expectError(exit.Erro.Usag, part.comm(&ctxz, &.{ "sync", "--wat" }));
try std.testing.expectEqual(@as(usize, 0), mck.call.items.len);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
