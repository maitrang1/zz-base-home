// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Sale text for one partner's cars: which cars need a new text, rewrite (AI or code only), check, save, write the copy-paste file
// Flo: partner's saved cars + sale copy > fingerprint against our latest version > live: rewrite up to max, save each at once > text file of every current car
// I/O: Dirs + Conf + AskFn (caller) > Sum counts; dry-run calls no AI and writes nothing
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const src = @import("st-srcz-read.zig"); const st = @import("st-part-sqli.zig"); const part = @import("ru-part-main.zig"); const rule = @import("ru-desc-rule.zig"); const call = @import("ru-desc-call.zig"); const logz = @import("lo-logz-line.zig");
// this many silent AI answers in a row end the run
const CF = .{ .stop = 3 };
// cars = in the partner's part; todo = new or changed text; made = AI text saved; orig = source wording saved; fail = AI silent (tried again next run); none = no copy yet or unreadable; left = over the cap
pub const Sum = struct { live: bool, ai: bool, cars: usize = 0, todo: usize = 0, same: usize = 0, made: usize = 0, orig: usize = 0, fail: usize = 0, none: usize = 0, left: usize = 0, file: []const u8 = "" };
pub const Job = struct { allo: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, dirz: dirs.Dirs, nich: cfgz.Nich, live: bool, maxz: usize, nowz: i64, ask: call.AskFn = call.ask };
const Todo = struct { copy: src.Copy, parts: rule.Parts, hash: []const u8, vers: i64 };
const Made = struct { titl: []const u8, capt: []const u8, sorc: []const u8 };
// null = the AI gave no answer: nothing is saved, the next run tries again
fn rewrite(job: Job, one: Todo) !?Made { const desc = job.conf.desc; var titl = one.copy.titl; var body = one.parts.body; var sorc: []const u8 = "orig";
if (desc.ai_on) { const smar = job.conf.smar; const raw = job.ask(job.allo, job.iozz, smar, job.dirz.data, try rule.prompt(job.allo, desc, titl, body, smar.titl_maxz)) catch return null; if (rule.parse(job.allo, raw)) |ans| { if (try rule.check(job.allo, smar, titl, body, ans)) |why| { logz.logz("desc", .warn, "AI text refused, source wording kept", why, one.copy.publ); } else { titl = ans.title; body = ans.desc; sorc = "ai"; } } else logz.logz("desc", .warn, "AI answer is not the asked JSON, source wording kept", "no title and desc", one.copy.publ); }
return .{ .titl = titl, .capt = try rule.layout(job.allo, desc, body, one.parts.pric, one.copy.publ), .sorc = sorc }; }
// only texts that match today's source and settings: a sold car or an old price never reaches the file
fn textFile(job: Job, fresh: *std.StringHashMapUnmanaged([]const u8)) !void { var outp: std.ArrayList(u8) = .empty; const gap = if (job.conf.desc.blan) "\n\n" else "\n"; for (try st.copyList(job.allo, job.dirz.outz)) |one| { const hash = fresh.get(one.priv) orelse continue; if (!std.mem.eql(u8, hash, one.hash)) continue; try outp.appendSlice(job.allo, try std.mem.concat(job.allo, u8, &.{ one.titl, gap, one.capt, gap, "----------", gap })); } const temp = try std.fmt.allocPrint(job.allo, "{s}.tmp", .{job.dirz.txtz}); const cwd = std.Io.Dir.cwd(); try cwd.writeFile(job.iozz, .{ .sub_path = temp, .data = outp.items }); try std.Io.Dir.rename(cwd, temp, cwd, job.dirz.txtz, job.iozz); }
pub fn run(job: Job) !Sum { const desc = job.conf.desc; var sum: Sum = .{ .live = job.live, .ai = desc.ai_on, .file = job.dirz.txtz };
if (desc.cont and desc.contact.len == 0) return error.NoCont;
_ = std.Io.Dir.cwd().statFile(job.iozz, job.dirz.outz, .{}) catch return error.NoBuild;
var cars: std.StringHashMapUnmanaged(void) = .empty; for (try part.shown(job.allo, job.iozz, job.dirz, job.nich, try st.load(job.allo, job.dirz.outz))) |row| try cars.put(job.allo, row.priv, {}); sum.cars = cars.count();
var have: std.StringHashMapUnmanaged(st.Copy) = .empty; for (try st.copyList(job.allo, job.dirz.outz)) |one| try have.put(job.allo, one.priv, one);
var list: std.ArrayList(Todo) = .empty; var fresh: std.StringHashMapUnmanaged([]const u8) = .empty; for (try src.copyList(job.allo, job.iozz, job.dirz.dbin, desc.chan)) |copy| { if (!cars.contains(copy.priv)) continue; const parts = try rule.split(job.allo, copy.capt, copy.publ) orelse { logz.logz("desc", .warn, "caption has no contact line with a price and this code, car skipped", "unknown shape", copy.publ); continue; }; const hash = try rule.hashOf(job.allo, desc, copy.titl, copy.capt); try fresh.put(job.allo, copy.priv, hash); const old = have.get(copy.priv); if (old != null and std.mem.eql(u8, old.?.hash, hash)) { sum.same += 1; continue; } try list.append(job.allo, .{ .copy = copy, .parts = parts, .hash = hash, .vers = if (old) |was| was.vers + 1 else 1 }); }
sum.none = sum.cars - fresh.count(); sum.todo = list.items.len; sum.left = sum.todo -| job.maxz; if (!job.live) return sum;
var miss: usize = 0; for (list.items[0..@min(list.items.len, job.maxz)], 0..) |one, indx| { const made = (try rewrite(job, one)) orelse { sum.fail += 1; miss += 1; if (miss < CF.stop) continue; sum.left += @min(list.items.len, job.maxz) - indx - 1; break; }; miss = 0; try st.copyAdd(job.allo, job.dirz.outz, .{ .priv = one.copy.priv, .publ = one.copy.publ, .vers = one.vers, .hash = one.hash, .sorc = made.sorc, .titl = made.titl, .capt = made.capt }, job.nowz); if (std.mem.eql(u8, made.sorc, "ai")) sum.made += 1 else sum.orig += 1; }
try textFile(job, &fresh); return sum; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
