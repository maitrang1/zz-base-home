// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ru-doma-move.zig
// Flo: alias every decl of the source > run its tests
// I/O: ru-doma-move.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ru-doma-move.zig");
const cl = zsrc.cl;
const sc = zsrc.sc;
const sr = zsrc.sr;
const jl = zsrc.jl;
const fa = zsrc.fa;
const ds = zsrc.ds;
const clk = zsrc.clk;
const tm = zsrc.tm;
const sn = zsrc.sn;
const CF = zsrc.CF;
const MoveErro = zsrc.MoveErro;
const Plan = zsrc.Plan;
const keepUntil = zsrc.keepUntil;
const taken = zsrc.taken;
const plan = zsrc.plan;
const record = zsrc.record;
const mark = zsrc.mark;
const ren = zsrc.ren;
const move = zsrc.move;
const Undone = zsrc.Undone;
const undo = zsrc.undo;
test "move renames, keeps prev config, writes a stub; undo restores and trashes the stub" {
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const io = std.testing.io;
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var rb: [1024]u8 = undefined;
const root = try a.dupe(u8, rb[0..try tmp.dir.realPath(io, &rb)]);
var r = sn.Result{};
try sn.create(io, a, "", root, .{ .domain = "old.com" }, &r);
try std.testing.expectError(MoveErro.NoUrls, plan(io, a, root, "old.com", "new.com", 1793007000));
try fa.writeAtomic(io, a, try sr.urlsPath(a, root, "old.com"), "{\"v\":1,\"origin\":\"https://old.com\",\"base\":\"\",\"urls\":[]}");
try std.testing.expectError(MoveErro.BadDomain, plan(io, a, root, "old.com", "New.com", 1793007000));
const p = try move(io, a, root, "old.com", "new.com", 1793007000);
try std.testing.expectEqualStrings("2027-10-26", p.keep_until);
var d = jl.Diag{};
const s = try sr.loadSite(io, a, root, "new.com", &d);
try std.testing.expectEqualStrings("new.com", s.domain.primary);
const stub = try sr.loadSite(io, a, root, "old.com", &d);
try std.testing.expect(stub.isStub());
try std.testing.expectEqualStrings("new.com", stub.redirect_to);
try std.testing.expect(fa.exists(io, try sr.sitePath(a, root, "new.com", CF.prev)));
try std.testing.expectEqual(@as(usize, 2), (try sr.load(io, a, root, &d)).len);
try std.testing.expectError(MoveErro.Taken, plan(io, a, root, "new.com", "old.com", 1793007000));
const u = try undo(io, a, .{}, root, "new.com", 1793007000);
try std.testing.expectEqualStrings("old.com", u.old);
try std.testing.expectEqual(@as(usize, 2), u.trashed);
const back = try sr.loadSite(io, a, root, "old.com", &d);
try std.testing.expect(!back.isStub());
try std.testing.expectEqual(@as(usize, 1), (try sr.load(io, a, root, &d)).len);
try std.testing.expect(!fa.exists(io, try sr.siteDir(a, root, "new.com")));
try std.testing.expectError(MoveErro.NoMove, undo(io, a, .{}, root, "old.com", 1793007000));
}
test "undo finishes a move killed after the folder rename (pending record, no stub, list unchanged)" {
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const io = std.testing.io;
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var rb: [1024]u8 = undefined;
const root = try a.dupe(u8, rb[0..try tmp.dir.realPath(io, &rb)]);
var r = sn.Result{};
try sn.create(io, a, "", root, .{ .domain = "old.com" }, &r);
const cfg_text = try fa.read(io, a, try sr.cfgPath(a, root, "old.com"), CF.max);
try record(io, a, root, "old.com", "old.com", "new.com", "pending", 1793007000);
try fa.writeAtomic(io, a, try sr.sitePath(a, root, "old.com", CF.prev), cfg_text);
try ren(io, try std.fs.path.join(a, &.{ root, ".cache", "old.com" }), try std.fs.path.join(a, &.{ root, ".cache", "new.com" }));
try ren(io, try sr.siteDir(a, root, "old.com"), try sr.siteDir(a, root, "new.com"));
const u = try undo(io, a, .{}, root, "new.com", 1793007000);
try std.testing.expectEqualStrings("old.com", u.old);
var d = jl.Diag{};
try std.testing.expect(!(try sr.loadSite(io, a, root, "old.com", &d)).isStub());
try std.testing.expect(!fa.exists(io, try sr.siteDir(a, root, "new.com")));
try std.testing.expectEqualStrings("old.com", (try sr.load(io, a, root, &d))[0].id);
try std.testing.expectError(MoveErro.NoMove, undo(io, a, .{}, root, "new.com", 1793007000));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
