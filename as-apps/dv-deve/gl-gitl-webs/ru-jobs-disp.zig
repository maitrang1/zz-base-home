// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Map a job name to its row, risk class (A auto, G guarded, H assist), proof level
// Flo: catalog jobs (ru-jobs-tabl) > exec by name > class from code (never the AI)
// I/O: job name + Args (caller) > runs the job; risky(): true when it needs the owner's approval; rows for `gl-gitl-webs jobs`
// ===================================================================
const std = @import("std"); const task = @import("ru-task-runn.zig"); const jobs = @import("ru-jobs-tabl.zig"); const jrun = @import("ru-jobs-main.zig");
pub const Row = struct { name: []const u8, risk: u8, cls: u8, kind: []const u8, hint: []const u8, proof: []const u8 };
const LIVE = [_][]const u8{};
const HAND = [_][]const u8{ "acct-close", "proj-drop", "group-drop", "card-add", "plan-buy", "sub-cancel", "bill-pay", "namespace-drop" };
fn inList(list: []const []const u8, name: []const u8) bool { for (list) |lv| { if (std.mem.eql(u8, lv, name)) return true; } return false; }
fn proofOf(name: []const u8) []const u8 { if (inList(&LIVE, name)) return "live"; return "mock"; }
pub fn classOf(name: []const u8, risk: jobs.Risk) u8 { if (inList(&HAND, name)) return 'H'; return if (risk == .x) 'G' else 'A'; }
pub fn rowCount() usize { return jobs.JOBS.len; }
pub fn rowAt(idx: usize) Row { const jb = jobs.JOBS[idx]; return .{ .name = jb.name, .risk = if (jb.risk == .x) 'x' else 'w', .cls = classOf(jb.name, jb.risk), .kind = @tagName(jb.kind), .hint = jb.hint, .proof = proofOf(jb.name) }; }
pub fn known(name: []const u8) bool { return jobs.find(name) != null; }
pub fn risky(ctx: *task.Ctx, name: []const u8, tsk: task.Args) bool { _ = ctx; _ = tsk; const jb = jobs.find(name) orelse return false; return jb.risk == .x; }
pub fn exec(ctx: *task.Ctx, job: []const u8, tsk: task.Args) !void { const jb = jobs.find(job) orelse return error.NoJob; const cnt = try jrun.run(ctx, jb, tsk); task.say(ctx, "{s}: {d} done", .{ job, cnt }); }
pub fn fromRef(ref: @import("cf-conf-load.zig").JobRef) task.Args { return .{ .text = ref.text, .to = ref.to, .url = ref.url, .title = ref.title, .price = ref.price, .desc = ref.desc, .group = ref.group, .photo = ref.photo, .opt = ref.opt, .date = ref.date, .time = ref.time, .catg = ref.catg, .cond = ref.cond, .loca = ref.loca, .maxn = ref.maxn }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
