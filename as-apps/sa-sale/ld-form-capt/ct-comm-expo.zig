// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: expo command: leads with email as a pn-part-dire import file
// Flo: refuse an existing file > read leads with email > one JSON line each > dry: count only > live: temp file + rename
// I/O: Ctxz (--file, --limit) > JSONL file for `pn-part-dire impo`; stdout summary
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const rows = @import("st-lead-rows.zig"); const expo = @import("ru-expo-line.zig");
const CF = .{ .tail = ".tmp" };
const Expo = struct { file: []const u8, leads: usize, no_email: i64, mode: []const u8 };
fn haveFile(ctx2: *ctx3.Ctxz, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(ctx2.iozz, path, .{}) catch return false; return true; }
pub fn runzExpo(ctx2: *ctx3.Ctxz) !u8 { const path = try ctx3.reqz(ctx2.args.file, "--file"); if (path.len == 0) return error.BadFile; if (haveFile(ctx2, path)) return error.FileHave; var body: std.ArrayList(u8) = .empty; var cnt: usize = 0; var noml: i64 = 0; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); noml = try rows.countNoml(&dbzz); for (try rows.listMail(&dbzz, ctx2.allo, ctx3.limzOf(ctx2, ctx2.conf.expo_rows_maxz, ctx2.conf.expo_rows_maxz))) |lead| { try body.appendSlice(ctx2.allo, try expo.lineMake(ctx2.allo, lead)); try body.append(ctx2.allo, '\n'); cnt += 1; } }
if (ctx2.args.live) { const temp = try std.mem.concat(ctx2.allo, u8, &.{ path, CF.tail }); std.Io.Dir.cwd().writeFile(ctx2.iozz, .{ .sub_path = temp, .data = body.items, .flags = .{ .exclusive = true } }) catch return error.FileHave; errdefer std.Io.Dir.cwd().deleteFile(ctx2.iozz, temp) catch {}; std.Io.Dir.renamePreserve(std.Io.Dir.cwd(), temp, std.Io.Dir.cwd(), path, ctx2.iozz) catch |err3| return if (err3 == error.PathAlreadyExists) error.FileHave else err3; }
const outp: Expo = .{ .file = path, .leads = cnt, .no_email = noml, .mode = if (ctx2.args.live) "written" else "dry-run" }; try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outp, try std.fmt.allocPrint(ctx2.allo, "expo | {s} | leads {d} | no email {d} | {s}", .{ path, cnt, noml, outp.mode }))); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
