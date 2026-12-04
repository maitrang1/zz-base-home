// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: add and load commands: record one item (chat message or review) or a JSONL file of them, all-or-nothing, safe to repeat
// Flo: build or read lines > check all > plan (repeat / clash) against live state > dry-run stops here > lock > one transaction: insert new items > print
// I/O: Ctxz with --kind --chan --cid --evid [--text --star --ctx --at] or --file (caller) > stdout line or JSON, exit 0 / 2 bad input / 4 clash or lock
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const load = @import("ru-repl-load.zig"); const vali = @import("ru-repl-vali.zig"); const lock = @import("ru-lock-main.zig");
const Addz = struct { evid: []const u8, kind: []const u8, chan: []const u8, cid: []const u8, star: u8, at_ms: i64, due_ms: i64, mode: []const u8 };
const Load = struct { file: []const u8, lines: usize, new: usize, repeat: usize, mode: []const u8 };
fn planRun(ctx2: *ctx3.Ctxz, lines: []const vali.Line, nowz: i64) !load.Plan { { var peek = try ctx3.dbOpen(ctx2, .dry); defer peek.close(); const plan = try load.plan(ctx2.allo, &peek, lines); if (!ctx2.args.live) return plan; }
var lokz = try lock.take(ctx2.allo, ctx2.iozz, ctx2.dirz); defer lokz.release(); var dbzz = try ctx3.dbOpen(ctx2, .live); defer dbzz.close(); try dbzz.begi(); errdefer dbzz.roll(); const plan = try load.plan(ctx2.allo, &dbzz, lines); try load.apply(&dbzz, ctx2.conf, plan.newz, ctx2.runz, nowz); try dbzz.comm(); return plan; }
pub fn runzAddz(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; const nowz = try ctx3.nowzMill(ctx2); const line: vali.Line = .{ .evid = try ctx3.reqz(args.evid, "--evid"), .kind = try ctx3.reqz(args.kind, "--kind"), .chan = try ctx3.reqz(args.chan, "--chan"), .cid = try ctx3.reqz(args.cidz, "--cid"), .text = args.text orelse "", .star = args.star orelse 0, .ctx = args.ctxz orelse "", .at = nowz }; try vali.lineChek(ctx2.conf, line, ctx3.realMill(ctx2)); const plan = try planRun(ctx2, &.{line}, nowz);
const mode = if (plan.newz.len == 0) "repeat" else if (args.live) "recorded" else "dry-run"; const outp: Addz = .{ .evid = line.evid, .kind = line.kind, .chan = line.chan, .cid = line.cid, .star = line.star, .at_ms = line.at, .due_ms = vali.duezOf(ctx2.conf, line.kind, line.at), .mode = mode };
try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outp, try std.fmt.allocPrint(ctx2.allo, "add | {s} | {s} | cid {s} | evid {s} | due {s} | {s}", .{ line.kind, line.chan, line.cid, line.evid, try ctx3.isoz(ctx2.allo, outp.due_ms), mode }))); return 0; }
pub fn runzLoad(ctx2: *ctx3.Ctxz) !u8 { const path = try ctx3.reqz(ctx2.args.file, "--file"); const nowz = try ctx3.nowzMill(ctx2); const byte = std.Io.Dir.cwd().readFileAlloc(ctx2.iozz, path, ctx2.allo, .limited(16777216)) catch return error.BadFile; const lines = try load.fileRead(ctx2.allo, ctx2.conf, byte, ctx3.realMill(ctx2)); const plan = try planRun(ctx2, lines, nowz);
const outp: Load = .{ .file = path, .lines = lines.len, .new = plan.newz.len, .repeat = plan.repe, .mode = if (ctx2.args.live) "recorded" else "dry-run" }; try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outp, try std.fmt.allocPrint(ctx2.allo, "load | {s} | lines {d} | new {d} | repeat {d} | {s}", .{ outp.file, outp.lines, outp.new, outp.repeat, outp.mode }))); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
