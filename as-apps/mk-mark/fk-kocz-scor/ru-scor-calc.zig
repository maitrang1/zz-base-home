// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The fake-follower score: 9 integer rules over public numbers, a verdict, and the reasons
// Flo: each rule needs its inputs (unknown = -1 = rule skipped) > points > sum capped at 100 > verdict by cut-offs and by how many rules could run
// I/O: Sig + Cuts (caller) > Res{scor, verd, know, reas} (arena owned)
// ===================================================================
const std = @import("std");
pub const Sig = struct { foll: i64 = -1, folg: i64 = -1, post: i64 = -1, acct: i64 = -1, like: i64 = -1, comm: i64 = -1, uniq: i64 = -1, spam: i64 = -1, grow: i64 = -1, bio: i64 = -1, pic: i64 = -1 };
pub const Cuts = struct { warn: i64 = 30, risk: i64 = 60, minr: i64 = 3 };
pub const Res = struct { scor: i64, verd: []const u8, know: i64, reas: []const u8 };
const Acc = struct { allo: std.mem.Allocator, sum: i64 = 0, know: i64 = 0, reas: std.ArrayList(u8) = .empty,
fn hit(self: *Acc, code: []const u8, pts: i64) !void { if (pts <= 0) return; self.sum += pts; if (self.reas.items.len > 0) try self.reas.append(self.allo, ' '); try self.reas.appendSlice(self.allo, try std.fmt.allocPrint(self.allo, "{s}:{d}", .{ code, pts })); } };
pub fn engBps(like: i64, comm: i64, foll: i64) i64 { return @divFloor((like + comm) * 10000, foll); }
pub fn calc(allo: std.mem.Allocator, sig: Sig, cuts: Cuts) !Res { var acc: Acc = .{ .allo = allo };
if (sig.foll >= 1000 and sig.like >= 0 and sig.comm >= 0) { acc.know += 1; const bps = engBps(sig.like, sig.comm, sig.foll); if (bps < 30) try acc.hit("engl", 25) else if (bps < 80) try acc.hit("engl", 10); if (sig.foll >= 10000 and bps > 2500) try acc.hit("engh", 10); }
if (sig.foll >= 0 and sig.folg >= 0) { acc.know += 1; if (sig.foll < 5000 and sig.folg >= sig.foll * 3) try acc.hit("foly", 10); }
if (sig.uniq >= 0) { acc.know += 1; if (sig.uniq < 40) try acc.hit("uniq", 20) else if (sig.uniq < 60) try acc.hit("uniq", 8); }
if (sig.spam >= 0) { acc.know += 1; if (sig.spam > 30) try acc.hit("spam", 15) else if (sig.spam > 15) try acc.hit("spam", 5); }
if (sig.grow >= 0) { acc.know += 1; if (sig.grow >= 50) try acc.hit("grow", 20) else if (sig.grow >= 20) try acc.hit("grow", 10); }
if (sig.acct >= 0 and sig.foll >= 0) { acc.know += 1; if (sig.acct < 30 and sig.foll >= 10000) try acc.hit("newa", 15); }
if (sig.post >= 0 and sig.foll >= 0) { acc.know += 1; if (sig.post < 5 and sig.foll >= 10000) try acc.hit("fewp", 10); }
if (sig.bio >= 0 or sig.pic >= 0) { acc.know += 1; if (sig.bio == 0) try acc.hit("bio0", 5); if (sig.pic == 0) try acc.hit("pic0", 5); }
const scor = @min(acc.sum, 100); const verd: []const u8 = if (acc.know < cuts.minr) "unkn" else if (scor >= cuts.risk) "risk" else if (scor >= cuts.warn) "warn" else "clea"; return .{ .scor = scor, .verd = verd, .know = acc.know, .reas = acc.reas.items }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
