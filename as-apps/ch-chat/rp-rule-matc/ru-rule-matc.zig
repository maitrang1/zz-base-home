// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Choose the best rule for a customer message and build the answer
// Flo: rules in priority order > skip rules with a not-phrase > longest keyword found as whole words > first best wins > fill {name} and {rule} > Rply
// I/O: rule rows + folded message + ids (caller) > Hit, Rply (arena owned)
// ===================================================================
const std = @import("std"); const rows = @import("st-rule-rows.zig"); const vali = @import("ru-rule-vali.zig"); const fold = @import("ru-text-fold.zig"); const cfgz = @import("cf-conf-load.zig");
pub const Hit = struct { rule: rows.Rule, mtch: []const u8, wrdz: usize };
pub const Rply = struct { rulz: []const u8, intn: []const u8, chan: []const u8, mtch: []const u8, text: []const u8, repl: []const vali.Repl, botz: bool = true, matc: bool, evid: []const u8, cidz: []const u8, repe: bool = false };
fn notzHave(nots: []const []const u8, folded: []const u8) bool { for (nots) |one| { if (fold.hasPhrase(folded, one)) return true; } return false; }
fn kwdzBest(kwds: []const []const u8, folded: []const u8) ?[]const u8 { var bstz: ?[]const u8 = null; var bstw: usize = 0; for (kwds) |one| { if (!fold.hasPhrase(folded, one)) continue; const wrdz = fold.wordCnt(one); if (bstz == null or wrdz > bstw or (wrdz == bstw and one.len > bstz.?.len)) { bstz = one; bstw = wrdz; } } return bstz; }
pub fn best(allo: std.mem.Allocator, lisz: []const rows.Rule, folded: []const u8) ?Hit { var hitz: ?Hit = null; for (lisz) |rule| { if (hitz) |cur| { if (rule.prio < cur.rule.prio) break; } const kwds = vali.listRead(allo, rule.kwdz) catch continue; const nots = vali.listRead(allo, rule.nots) catch continue; if (notzHave(nots, folded)) continue; const mtch = kwdzBest(kwds, folded) orelse continue; const wrdz = fold.wordCnt(mtch); if (hitz) |cur| { if (wrdz < cur.wrdz or (wrdz == cur.wrdz and mtch.len <= cur.mtch.len)) continue; } hitz = .{ .rule = rule, .mtch = mtch, .wrdz = wrdz }; } return hitz; }
pub fn rplyBuil(allo: std.mem.Allocator, conf: cfgz.Conf, hitz: Hit, evid: []const u8, cidz: []const u8, name: []const u8) !Rply { const raws = try vali.replRead(allo, hitz.rule.repl); const reps = try allo.alloc(vali.Repl, raws.len); for (raws, 0..) |one, indx| reps[indx] = .{ .title = one.title, .payload = try vali.paylFill(allo, one.payload, hitz.rule.rulz) }; const text = try vali.bodyFill(allo, hitz.rule.body, if (name.len > 0) name else conf.name_dflt); return .{ .rulz = hitz.rule.rulz, .intn = hitz.rule.intn, .chan = hitz.rule.chan, .mtch = hitz.mtch, .text = text, .repl = reps, .matc = true, .evid = evid, .cidz = cidz }; }
pub fn rplyMiss(chan: []const u8, evid: []const u8, cidz: []const u8) Rply { return .{ .rulz = "", .intn = "", .chan = chan, .mtch = "", .text = "", .repl = &.{}, .matc = false, .evid = evid, .cidz = cidz }; }
pub fn inptKeyz(allo: std.mem.Allocator, chan: []const u8, cidz: []const u8, name: []const u8, folded: []const u8) ![]const u8 { return fold.hashHex(allo, &.{ chan, cidz, name, folded }); }
pub fn rplyJson(allo: std.mem.Allocator, rply: Rply) ![]const u8 { return std.json.Stringify.valueAlloc(allo, rply, .{}); }
pub fn rplyRead(allo: std.mem.Allocator, json: []const u8) !Rply { return std.json.parseFromSliceLeaky(Rply, allo, json, .{ .allocate = .alloc_always }) catch return error.SqliStep; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
