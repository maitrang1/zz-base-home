// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The 2 commands: chek (one answer against one profile), prof (the profiles) > plain lines (or JSON)
// Flo: Ctxz > profile > text from --text, --file or stdin (size cap) > chekOne > format > exit 0 ok / 4 rejected
// I/O: Ctxz + text > stdout (plain text or JSON); reads only, writes nothing
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const cfgz = @import("cf-conf-load.zig"); const rc = @import("ru-chek-main.zig");
const CF = .{ .rejt = 4 };
const Line = struct { name: []const u8, kind: []const u8, minz: u32, maxz: u32, keys: []const []const u8 };
fn pf(ctx2: *const ctx3.Ctxz, comptime fmt: []const u8, args: anytype) ![]const u8 { return std.fmt.allocPrint(ctx2.allo, fmt, args); }
fn textGet(ctx2: *const ctx3.Ctxz) ![]const u8 { const maxz: usize = @as(usize, ctx2.conf.text_maxz_kb) * 1024; if (ctx2.args.text) |text| { if (text.len > maxz) return error.TooBig; return text; } if (ctx2.args.file.len > 0 and !std.mem.eql(u8, ctx2.args.file, "-")) { return std.Io.Dir.cwd().readFileAlloc(ctx2.iozz, ctx2.args.file, ctx2.allo, .limited(maxz + 1)) catch |err3| { if (err3 == error.StreamTooLong) return error.TooBig; return error.NoInput; }; }
var buf: [4096]u8 = undefined; var rdr = std.Io.File.stdin().readerStreaming(ctx2.iozz, &buf); const byte = rdr.interface.allocRemaining(ctx2.allo, .limited(maxz + 1)) catch |err3| { if (err3 == error.StreamTooLong) return error.TooBig; return err3; }; if (byte.len > maxz) return error.TooBig; return byte; }
pub fn runzChek(ctx2: *ctx3.Ctxz) !u8 { const prof = cfgz.profOf(ctx2.conf, ctx2.args.prof) orelse return error.NoProf; const text = try textGet(ctx2); const r = try rc.chekOne(ctx2.allo, ctx2.conf, prof, text); var plai: std.ArrayList(u8) = .empty; try plai.appendSlice(ctx2.allo, try pf(ctx2, "{s} | profile {s} | {d} characters | faults {d}", .{ if (r.okay) "ok" else "rejected", r.prof, r.chrz, r.whys.len }));
for (r.whys) |one| try plai.appendSlice(ctx2.allo, try pf(ctx2, "\n{s} | {s}", .{ one.code, one.what })); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, r, plai.items)); return if (r.okay) 0 else CF.rejt; }
pub fn runzProf(ctx2: *ctx3.Ctxz) !u8 { var rows: std.ArrayList(Line) = .empty; var plai: std.ArrayList(u8) = .empty; try plai.appendSlice(ctx2.allo, try pf(ctx2, "gd-outp-chek {s} | profiles {d} | junk phrases {d} | input cap {d} KB", .{ ctx3.VERS, ctx2.conf.prof_list.len, ctx2.conf.junk_list.len, ctx2.conf.text_maxz_kb }));
for (ctx2.conf.prof_list) |one| { var keys: std.ArrayList([]const u8) = .empty; for (one.keys) |kk| try keys.append(ctx2.allo, try pf(ctx2, "{s}:{s}{s}", .{ kk.name, kk.type, if (kk.need) "" else "?" })); try rows.append(ctx2.allo, .{ .name = one.name, .kind = one.kind, .minz = one.minz, .maxz = one.maxz, .keys = keys.items }); try plai.appendSlice(ctx2.allo, try pf(ctx2, "\n{s} | {s} | {d}-{d} characters{s}{s}", .{ one.name, one.kind, one.minz, one.maxz, if (keys.items.len > 0) " | keys " else "", try std.mem.join(ctx2.allo, ", ", keys.items) })); }
try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, .{ .profs = rows.items }, plai.items)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
