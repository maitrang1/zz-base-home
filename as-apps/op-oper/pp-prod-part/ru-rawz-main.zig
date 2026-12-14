// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The seller's own words for one partner's cars, cleaned to one line, one editable file per car, never overwritten
// Flo: partner's cars still for sale, newest post first > skip cars with a file > clean > live: AI check, write <code>.txt (or <code>.check.txt)
// I/O: Dirs + Conf + AskFn (caller) > Sum; dry-run calls no AI and writes nothing
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const src = @import("st-srcz-read.zig"); const rsrc = @import("st-srcz-rawz.zig"); const st = @import("st-part-sqli.zig"); const part = @import("ru-part-main.zig"); const clea = @import("ru-rawz-clea.zig"); const call = @import("ru-desc-call.zig"); const logz = @import("lo-logz-line.zig");
const CF = .{ .stop = 3, .done = [_][]const u8{ "sold", "gone", "hide" } };
pub const Item = struct { code: []const u8, text: []const u8, check: bool };
// cars = for sale in the partner's part; have = already a file; todo = no file yet; made/check = files written; fail = AI silent; none = no seller text
pub const Sum = struct { live: bool, ai: bool, cars: usize = 0, have: usize = 0, todo: usize = 0, made: usize = 0, check: usize = 0, fail: usize = 0, none: usize = 0, left: usize = 0, fold: []const u8 = "", list: []const Item = &.{} };
pub const Job = struct { allo: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, dirz: dirs.Dirs, nich: cfgz.Nich, live: bool, maxz: usize, ask: call.AskFn = call.ask };
fn sale(stat: []const u8) bool { for (CF.done) |one| { if (std.mem.eql(u8, one, stat)) return false; } return true; }
fn exists(job: Job, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(job.iozz, path, .{}) catch return false; return true; }
fn leaf(job: Job, fold: []const u8, code: []const u8, ext: []const u8) ![]const u8 { return std.fs.path.join(job.allo, &.{ fold, try std.mem.concat(job.allo, u8, &.{ code, ext }) }); }
// null = the AI gave no answer: nothing is written, the next run tries again
fn aiPass(job: Job, line: clea.Line) !?clea.Line { if (!job.conf.desc.ai_on) return line; const answ = job.ask(job.allo, job.iozz, job.conf.smar, job.dirz.data, try clea.prompt(job.allo, line.text)) catch return null; return clea.aiCut(job.allo, line, answ, job.conf.desc.raw_join); }
pub fn run(job: Job) !Sum { const desc = job.conf.desc; if (desc.raw_tail.len == 0) return error.NoTail;
_ = std.Io.Dir.cwd().statFile(job.iozz, job.dirz.outz, .{}) catch return error.NoBuild;
const fold = job.dirz.rawz; var sum: Sum = .{ .live = job.live, .ai = desc.ai_on, .fold = fold };
var cars: std.StringHashMapUnmanaged(void) = .empty; for (try part.shown(job.allo, job.iozz, job.dirz, job.nich, try st.load(job.allo, job.dirz.outz))) |row| try cars.put(job.allo, row.priv, {});
var prod: std.StringHashMapUnmanaged(src.Prod) = .empty; for (try src.prodList(job.allo, job.iozz, job.dirz.pmdb)) |one| { if (sale(one.stat) and cars.contains(one.priv)) try prod.put(job.allo, one.priv, one); } sum.cars = prod.count();
var chat = try rsrc.Chat.open(job.iozz, job.dirz.pbdb, job.dirz.zadb); defer chat.close();
var list: std.ArrayList(Item) = .empty; var miss: usize = 0; var took: usize = 0; var seen: usize = 0;
for (try rsrc.postList(job.allo, job.iozz, job.dirz.pmdb)) |post| { const one = prod.get(post.priv) orelse continue; seen += 1; const path = try leaf(job, fold, one.publ, ".txt"); const hold = try leaf(job, fold, one.publ, ".check.txt"); if (exists(job, path) or exists(job, hold)) { sum.have += 1; continue; }
const clean = try clea.oneLine(job.allo, try chat.texts(job.allo, post.bund), desc.raw_join); if (clean.text.len == 0) { sum.none += 1; continue; } sum.todo += 1; if (took >= job.maxz or miss >= CF.stop) { sum.left += 1; continue; } took += 1;
if (!job.live) { try list.append(job.allo, .{ .code = one.publ, .text = try clea.withTail(job.allo, clean.text, desc.raw_tail, desc.raw_join), .check = clean.check }); continue; }
const done = (try aiPass(job, clean)) orelse { logz.logz("raw", .warn, "AI check gave no answer, car not saved", "tried again next run", one.publ); sum.fail += 1; miss += 1; continue; }; miss = 0;
const text = try clea.withTail(job.allo, done.text, desc.raw_tail, desc.raw_join); try std.Io.Dir.cwd().createDirPath(job.iozz, fold); try std.Io.Dir.cwd().writeFile(job.iozz, .{ .sub_path = if (done.check) hold else path, .data = text, .flags = .{ .exclusive = true } });
if (done.check) sum.check += 1 else sum.made += 1; try list.append(job.allo, .{ .code = one.publ, .text = text, .check = done.check }); }
sum.none += sum.cars - seen; sum.list = list.items; return sum; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
