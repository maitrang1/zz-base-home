// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Real-exe tests: the built ax-aler-dedu on a scratch conf + a fake hb DB: exit codes 0/2/4, JSON docs, dry-run writes nothing, live writes, list, show, lock released, hb DB untouched
// Flo: fixture + conf file > run zig-out/bin/ax-aler-dedu with args > assert exit code, stdout, files
// I/O: scratch folder only; never the real hb DB
// Run: zig build test -Dfile=te-exez-aler-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const fx = @import("te-aler-fixt.zig");
const tt = std.testing; const eq = tt.expectEqual;
const Resu = struct { code: u8, outp: []const u8 };
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
fn fileHas(path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(tt.io, path, .{}) catch return false; return true; }
fn confPath(f: *fx.Fx) ![]const u8 { return std.fmt.allocPrint(f.ar.allocator(), "{s}/c.json", .{f.root}); }
fn confPut(f: *fx.Fx) !void { const aa = f.ar.allocator(); const data = try std.json.Stringify.valueAlloc(aa, f.dirz.data, .{}); const hbpz = try std.json.Stringify.valueAlloc(aa, f.dirz.hbdb, .{}); const text = try std.fmt.allocPrint(aa, "{{\"data_dirz_wind\":{s},\"data_dirz_unix\":{s},\"hb_dbzz_wind\":{s},\"hb_dbzz_unix\":{s},\"dbnc_mins\":0,\"esca_mins\":0,\"quie_from\":0,\"quie_toto\":0}}", .{ data, data, hbpz, hbpz }); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = try confPath(f), .data = text }); }
fn exec(f: *fx.Fx, args: []const []const u8) !Resu { const aa = f.ar.allocator(); const cwdz = try std.process.currentPathAlloc(tt.io, aa); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "ax-aler-dedu.exe" else "ax-aler-dedu" })); try argv.appendSlice(aa, args); try argv.append(aa, "--conf"); try argv.append(aa, try confPath(f)); const res = try std.process.run(aa, tt.io, .{ .argv = argv.items }); return .{ .code = switch (res.term) { .exited => |cc| cc, else => 255 }, .outp = res.stdout }; }
fn json(f: *fx.Fx, text: []const u8) !std.json.Value { return std.json.parseFromSliceLeaky(std.json.Value, f.ar.allocator(), std.mem.trim(u8, text, " \r\n"), .{}); }
fn shaOf(f: *fx.Fx, path: []const u8) ![32]u8 { const byte = try std.Io.Dir.cwd().readFileAlloc(tt.io, path, f.ar.allocator(), .limited(1 << 24)); var outp: [32]u8 = undefined; std.crypto.hash.sha2.Sha256.hash(byte, &outp, .{}); return outp; }
test "usage 2; help 0; stat; dry-run writes nothing; live: incident + ready alert; list, show; lock gone; hb untouched; hb missing = 4" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try confPut(&f); try f.evAdd("pm-prod-mast", "redz", 1_000_000); const hbsh = try shaOf(&f, f.dirz.hbdb);
try eq(@as(u8, 2), (try exec(&f, &.{})).code); try eq(@as(u8, 0), (try exec(&f, &.{"help"})).code); for ([_][]const []const u8{ &.{ "list", "--live" }, &.{"show"}, &.{"zzzz"}, &.{ "show", "1" } }) |argv| try eq(@as(u8, 2), (try exec(&f, argv)).code);
try tt.expect(has((try exec(&f, &.{"stat"})).outp, "not built")); const dry = try exec(&f, &.{ "runz", "--json" }); try eq(@as(u8, 0), dry.code); try eq(@as(i64, 1), (try json(&f, dry.outp)).object.get("open").?.integer); try tt.expect(!fileHas(f.dirz.outz));
const live = try exec(&f, &.{ "runz", "--live" }); try eq(@as(u8, 0), live.code); try tt.expect(has(live.outp, "incidents new 1")); try tt.expect(has(live.outp, "ready now 1")); try tt.expect(!fileHas(try std.fs.path.join(f.ar.allocator(), &.{ f.dirz.data, "run-aler.lock" })));
const list = try exec(&f, &.{ "list", "--stat", "open" }); try tt.expect(has(list.outp, "#1 open app pm-prod-mast")); const show = try exec(&f, &.{ "show", "1" }); try eq(@as(u8, 0), show.code); try tt.expect(has(show.outp, "open redy")); try tt.expectEqualSlices(u8, &hbsh, &(try shaOf(&f, f.dirz.hbdb)));
f.hbdb.close(); try std.Io.Dir.cwd().rename(f.dirz.hbdb, std.Io.Dir.cwd(), try std.fmt.allocPrint(f.ar.allocator(), "{s}.away", .{f.dirz.hbdb}), tt.io); f.hbdb = try @import("st-stor-sqli.zig").Db.open(":memory:"); const gone = try exec(&f, &.{ "runz", "--json" }); try eq(@as(u8, 4), gone.code); try tt.expectEqualStrings("no_board", (try json(&f, gone.outp)).object.get("code").?.string); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
