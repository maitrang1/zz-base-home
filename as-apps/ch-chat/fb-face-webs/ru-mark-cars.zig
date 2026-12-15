// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Marketplace vehicle form: list one car, or rehearse it
// Flo: all fields present > type > photos > location > year, make, model, km, price > dropdowns > description > Next > tick groups > Publish (rehearse: point at it, never click) > screenshot > ledger
// I/O: Args year make model km body cond fuel trans price desc photo loca tick rehearse > Out; ledger row "year make model"
// ===================================================================
const std = @import("std"); const task = @import("ru-task-runn.zig"); const flow = @import("ru-flow-runz.zig"); const pack = @import("ut-loca-pack.zig");
// Facebook refuses a price of 1,000,000,000 and over typed in full: sellers drop the last three zeros
const CF = .{ .big = 1_000_000_000, .kilo = 1000, .form = 1500, .sugg = 1500, .phot = 5000, .cove = 4000, .next = 3000, .done = 90000 };
pub fn priceTyped(allo: std.mem.Allocator, price: []const u8) ![]const u8 { const num = std.fmt.parseInt(u64, price, 10) catch return error.BadUsage; return if (num >= CF.big) std.fmt.allocPrint(allo, "{d}", .{num / CF.kilo}) else price; }
// a screenshot is a help, never a reason to fail
fn shot(ctx: *task.Ctx) void { if (ctx.statd.len == 0) return; shotSave(ctx) catch |err| task.say(ctx, "no screenshot: {s}", .{@errorName(err)}); }
fn shotSave(ctx: *task.Ctx) !void { ctx.page.arm(ctx.conf.brow_time_seco * 1000); const res = try ctx.page.call(ctx.aren, "Page.captureScreenshot", "{}"); const b64 = (res.object.get("data") orelse return error.CdpError).string; const byt = try ctx.aren.alloc(u8, try std.base64.standard.Decoder.calcSizeForSlice(b64)); try std.base64.standard.Decoder.decode(byt, b64); const dirz = try std.fs.path.join(ctx.aren, &.{ ctx.statd, "shots" }); try std.Io.Dir.cwd().createDirPath(ctx.iozz, dirz); const path = try std.fmt.allocPrint(ctx.aren, "{s}{c}cars-{d}.png", .{ dirz, std.fs.path.sep, task.nowMs(ctx) }); try std.Io.Dir.cwd().writeFile(ctx.iozz, .{ .sub_path = path, .data = byt }); task.say(ctx, "screenshot: {s}", .{path}); }
const Form = struct { ctx: *task.Ctx, list: std.ArrayList(flow.Step) = .empty,
fn add(self: *Form, stp: flow.Step) !void { try self.list.append(self.ctx.aren, stp); }
fn labs(self: *Form, key: []const u8) []const []const u8 { return pack.lab(self.ctx.conf, key); }
fn text(self: *Form, lab: []const []const u8, val: []const u8) !void { try self.add(.{ .op = .typez, .labs = lab, .text = val }); }
fn pick(self: *Form, key: []const u8, val: []const u8) !void { try self.add(.{ .op = .select, .role = "combobox", .labs = self.labs(key), .text = val }); } };
pub const Split = struct { cover: []const u8, rest: []const u8 };
pub fn coverSplit(photo: []const u8) Split { const at = std.mem.findScalar(u8, photo, '|') orelse return .{ .cover = photo, .rest = "" }; return .{ .cover = photo[0..at], .rest = photo[at + 1 ..] }; }
fn stepsOf(ctx: *task.Ctx, args: task.Args) ![]const flow.Step { var frm: Form = .{ .ctx = ctx };
try frm.add(task.goStep(ctx.conf.path_mark_cars));
// the other fields appear only after the vehicle type is chosen
try frm.add(.{ .op = .click, .role = "combobox", .labs = frm.labs("cars_type") }); try frm.add(.{ .op = .click, .role = "option", .labs = frm.labs("cars_optn") }); try frm.add(.{ .op = .wait, .ms = CF.form });
const sp = coverSplit(args.photo); try frm.add(.{ .op = .upload, .text = sp.cover }); if (sp.rest.len > 0) { try frm.add(.{ .op = .wait, .ms = CF.cove }); try frm.add(.{ .op = .upload, .text = sp.rest }); }
// the location comes pre-filled: the place step clears it, types the city, takes the first suggestion and checks it took
if (args.loca.len > 0) try frm.add(.{ .op = .place, .role = "combobox", .labs = frm.labs("mark_loca"), .text = args.loca });
try frm.pick("cars_year", args.year); try frm.text(frm.labs("cars_make"), args.make); try frm.text(frm.labs("cars_modl"), args.model); try frm.text(frm.labs("cars_mile"), args.km); try frm.text(ctx.conf.labl_mark_pric, try priceTyped(ctx.aren, args.price));
try frm.pick("cars_body", args.body); try frm.pick("cars_cond", args.cond); try frm.pick("cars_fuel", args.fuel); try frm.pick("cars_gear", args.trans);
if (args.desc.len > 0) try frm.text(ctx.conf.labl_mark_desc, args.desc);
try frm.add(.{ .op = .wait, .ms = CF.phot }); try frm.add(.{ .op = .click, .labs = frm.labs("mark_next") }); try frm.add(.{ .op = .wait, .ms = CF.next });
var itr = std.mem.splitScalar(u8, args.tick, '|'); while (itr.next()) |one| { if (one.len > 0) try frm.add(.{ .op = .toggle, .labs = try ctx.aren.dupe([]const u8, &.{one}), .text = "on" }); }
if (args.rehearse) { try frm.add(.{ .op = .hover, .labs = ctx.conf.labl_mark_subm }); } else { try frm.add(.{ .op = .click, .labs = ctx.conf.labl_mark_subm, .commit = true }); try frm.add(.{ .op = .expect, .labs = ctx.conf.labl_mark_done, .ms = CF.done }); }
return frm.list.items; }
pub fn carsRun(ctx: *task.Ctx, args: task.Args) !task.Out { for ([_][]const u8{ args.year, args.make, args.model, args.km, args.body, args.cond, args.fuel, args.trans, args.price, args.photo }) |one| { if (one.len == 0) return error.BadUsage; }
const titl = try std.fmt.allocPrint(ctx.aren, "{s} {s} {s}", .{ args.year, args.make, args.model }); const what = try std.fmt.allocPrint(ctx.aren, "{s} car \"{s}\" for {s}", .{ if (args.rehearse) "rehearse" else "list", titl, args.price }); const stps = try stepsOf(ctx, args);
const hsh = try task.hashHex(ctx, try std.fmt.allocPrint(ctx.aren, "{s}|{s}|{s}|{s}", .{ titl, args.km, args.price, args.desc })); const key = try std.fmt.allocPrint(ctx.aren, "list-cars|{s}", .{hsh});
const out = (if (args.rehearse) task.rehearse(ctx, .mark, key, what, stps) else task.execWrite(ctx, .mark, key, what, false, stps)) catch |err| { shot(ctx); return err; };
if (out != .done) return out; shot(ctx);
if (args.rehearse) { task.say(ctx, "rehearsal: the form is filled and Publish was found; nothing was published", .{}); } else { _ = try ctx.store.ledgAdd(hsh, titl, args.group, task.nowMs(ctx)); }
return out; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
