// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The car command: listing files for one car
// Flo: paths > open the joined DB read-only > ru-cars-expo > write when live > report (exit 3 = a value needs you)
// I/O: Ctxz > stdout; files under data/car/<code>/ only with --live
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const cfgz = @import("cf-conf-load.zig"); const sqli = @import("st-stor-sqli.zig"); const expo = @import("ru-cars-expo.zig");
const CF = .{ .find = 3 };
const Resu = struct { code: []const u8, price: i64, saved: bool, dir: []const u8, miss: []const []const u8, media: usize, form: []const u8, dropped: expo.Drop, cove: []const u8 };
pub fn runzCar(ctx2: *ctx3.Ctxz) !u8 { if (!cfgz.nichHas(ctx2.conf, ctx2.args.nich)) return error.NoNich; const dirz = try ctx3.dirsGet(ctx2, ctx2.args.nich); _ = std.Io.Dir.cwd().statFile(ctx2.iozz, dirz.outz, .{}) catch return error.NoForm; var dbzz = try sqli.Db.openRo(dirz.outz); defer dbzz.close(); var car = try expo.carOf(ctx2.allo, &dbzz, ctx2.args.code, ctx2.conf.sale_stat, ctx2.conf.phot_mini); try expo.save(ctx2.allo, ctx2.iozz, dirz.data, &car, ctx2.args.live);
const miss = if (car.miss.len == 0) "none" else try std.mem.join(ctx2.allo, " ", car.miss); var plai: std.ArrayList(u8) = .empty; try plai.print(ctx2.allo, "{s} | {s} | price {d} | photos {d} (dropped doc {d} hold {d} pending {d}) | cover {s} | fill in: {s}\n{s}", .{ if (car.saved) "saved" else "dry-run (nothing saved)", car.code, car.price, car.media.len, car.drop.doc, car.drop.hold, car.drop.pend, if (car.cove.len == 0) "none" else car.cove, miss, car.form });
if (car.saved) try plai.print(ctx2.allo, "folder: {s}\nafter any blank is filled, preview with:\nfb-face-post mpla --part {s} --cars \"{s}{c}carz.txt\" --text \"{s}{c}desc.txt\" --media \"{s}\" --price {d}", .{ car.dir, ctx2.conf.part_iden, car.dir, std.fs.path.sep, car.dir, std.fs.path.sep, try std.mem.join(ctx2.allo, ",", car.media), car.price });
try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, Resu{ .code = car.code, .price = car.price, .saved = car.saved, .dir = car.dir, .miss = car.miss, .media = car.media.len, .form = car.form, .dropped = car.drop, .cove = car.cove }, plai.items)); return if (car.miss.len > 0) CF.find else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
