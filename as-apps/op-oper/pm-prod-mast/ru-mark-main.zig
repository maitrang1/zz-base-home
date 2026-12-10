// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: mark: a person sets one product's status (draf redy live sold gone hide); a joined product's code leads to the product it joined
// Flo: code (private, or public with forgiving lookup) > product > resolve joins > same status = no change > status row + event (sold | hide | stat) > row > commit (live) or rollback
// I/O: Args (caller) > Mark; our DB changes only when live
// ===================================================================
const std = @import("std"); const dirs = @import("cf-dirs-main.zig"); const id = @import("id-prod-keyz.zig"); const im = @import("ru-impo-main.zig"); const st = @import("ru-impo-stat.zig");
pub const STAT = [_][]const u8{ "draf", "redy", "live", "sold", "gone", "hide" };
pub const Args = struct { allo: std.mem.Allocator, iozz: std.Io, dirs: dirs.Dirs, nich: []const u8, code: []const u8, toto: []const u8, live: bool, nowz: ?i64 = null };
pub const Mark = struct { nich: []const u8, live: bool, prod_priv: []const u8 = "", prod_publ: []const u8 = "", asked: []const u8 = "", stat_from: []const u8 = "", stat_toto: []const u8 = "", chng: bool = false };
pub fn statOk(text: []const u8) bool { for (STAT) |one| { if (std.mem.eql(u8, one, text)) return true; } return false; }
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
// the private code as typed (lowercased), or the canonical public code; null = not a valid code
pub fn codeNorm(allo: std.mem.Allocator, text: []const u8) !?[]const u8 { const low = try std.ascii.allocLowerString(allo, text); if (std.mem.startsWith(u8, low, "pr_")) return if (id.privOkay(low)) low else null; const publ = id.publNorm(text) orelse return null; return try allo.dupe(u8, &publ); }
pub fn findAt(s: *const st.State, code: []const u8) ?usize { if (std.mem.startsWith(u8, code, "pr_")) return s.pidx.get(code); for (s.prods.items, 0..) |one, ix| { if (std.mem.eql(u8, one.publ, code)) return ix; } return null; }
pub fn markRun(a: Args) !Mark { if (!statOk(a.toto)) return error.BadUsage; const code = (try codeNorm(a.allo, a.code)) orelse return error.NoShow; if (!fileHas(a.iozz, a.dirs.outz)) return error.NoShow; var out = try im.outOpen(a.allo, a.iozz, a.dirs.outz, a.live); defer out.close(); _ = try im.profChek(a.allo, &out, a.nich); try out.begin(); errdefer out.rollback();
var repo: st.Repo = .{ .nich = a.nich, .live = a.live }; var s: st.State = .{ .allo = a.allo, .iozz = a.iozz, .out = &out, .nich = a.nich, .nowz = a.nowz orelse std.Io.Clock.real.now(a.iozz).toMilliseconds(), .repo = &repo }; try s.load(); const fond = findAt(&s, code) orelse return error.NoShow; const at = s.resolve(s.prods.items[fond].priv) orelse return error.NoShow;
var resu: Mark = .{ .nich = a.nich, .live = a.live, .prod_priv = s.prods.items[at].priv, .prod_publ = s.prods.items[at].publ, .asked = code, .stat_from = s.prods.items[at].stat, .stat_toto = a.toto }; if (std.mem.eql(u8, s.prods.items[at].stat, a.toto)) { out.rollback(); return resu; }
try s.stat(at, a.toto, "hand"); s.prods.items[at].updt = s.nowz; try out.prodUpd(s.prods.items[at]); const kind = if (std.mem.eql(u8, a.toto, "sold")) "sold" else if (std.mem.eql(u8, a.toto, "hide")) "hide" else "stat"; try s.evnt(kind, at, if (std.mem.eql(u8, kind, "stat")) a.toto else "hand"); resu.chng = true; if (a.live) try out.commit() else out.rollback(); return resu; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
