// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The cars command: pick the best ready car, then rehearse or post it as a Marketplace car listing
// Flo: Ctxz > partner > ledger history (read-only) > pick run > dry: lines | rehearse, live: stage files > mpla post
// I/O: Ctxz > stdout (text or JSON); dry-run changes nothing; rehearse and live stage pd-prod-data's car folder, then the mpla run decides
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const cfgz = @import("cf-conf-load.zig"); const ck = @import("ru-cars-pick.zig"); const pars = @import("ru-cars-pars.zig"); const st = @import("st-send-sqli.zig"); const tool = @import("ru-tool-call.zig"); const comm = @import("ct-comm-post.zig");
fn pf(ctx2: *const ctx3.Ctxz, comptime fmt: []const u8, args: anytype) ![]const u8 { return std.fmt.allocPrint(ctx2.allo, fmt, args); }
fn fileHas(ctx2: *const ctx3.Ctxz, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(ctx2.iozz, path, .{}) catch return false; return true; }
pub fn runzCars(ctx2: *ctx3.Ctxz) !u8 { const part = cfgz.partFind(ctx2.conf, ctx2.args.part) orelse return error.NoPart; const dirz = try ctx3.dirsGet(ctx2, part); var hist: []const pars.Hist = &.{}; if (fileHas(ctx2, dirz.outz)) { var out = try st.Out.openRo(dirz.outz); defer out.close(); hist = try out.hist(ctx2.allo); }
const nich = if (ctx2.args.nich.len > 0) ctx2.args.nich else ctx2.conf.cars_nich; const nowz: i64 = @intCast(std.Io.Clock.real.now(ctx2.iozz).toMilliseconds()); const cx: ck.Ctx = .{ .allo = ctx2.allo, .iozz = ctx2.iozz, .conf = ctx2.conf, .part = part, .pdex = dirz.pdex, .nich = nich, .nowz = nowz, .tool = tool.run, .hist = hist, .only = ctx2.args.code }; const r = try ck.run(cx);
var plai: std.ArrayList(u8) = .empty; try plai.appendSlice(ctx2.allo, try pf(ctx2, "cars | niche {s} | partner {s} | for sale {d} | scanned {d}", .{ r.nich, r.part, r.sale, r.scanned })); const shown = @min(r.skips.len, ctx2.conf.list_maxz); for (r.skips[0..shown]) |one| try plai.appendSlice(ctx2.allo, try pf(ctx2, "\n{s} | rank {d} | skip | {s}", .{ one.code, one.rank, one.whyz })); if (shown < r.skips.len) try plai.appendSlice(ctx2.allo, try pf(ctx2, "\n... {d} more skips (--json lists all)", .{r.skips.len - shown}));
const pick = r.pick orelse { try plai.appendSlice(ctx2.allo, "\nnone ready: nothing to post"); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, r, plai.items)); return 4; };
try plai.appendSlice(ctx2.allo, try pf(ctx2, "\nPICK {s} | rank {d} | price {d} | {s} | photos {d}", .{ pick.code, pick.rank, pick.pric, pick.titl, pick.media }));
if (!ctx2.args.live and !ctx2.args.rehearse) { try plai.appendSlice(ctx2.allo, "\nnothing posted: add --rehearse (fills the form, never publishes) or --live"); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, r, plai.items)); return 0; }
if (!ctx2.args.json) try ctx3.outz(ctx2, plai.items); const stg = try ck.stage(cx, pick.code); ctx2.args.cmdz = "mpla"; ctx2.args.cars = stg.cars; ctx2.args.text = stg.text; ctx2.args.media = stg.media; ctx2.args.price = try pf(ctx2, "{d}", .{stg.price}); ctx2.args.code = pick.code; return comm.runzPost(ctx2); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
