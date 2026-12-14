// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Drive the Zalo app to the diary composer and post
// Flo: keyboard > push media > restart Zalo > run the config steps on what the screen shows > post step only when live
// I/O: Andr + Conf + text, media > where it ended; a screen that does not match stops the run
// ===================================================================
const std = @import("std"); const ctxz = @import("ct-ctrl-ctxz.zig"); const load = @import("ru-post-load.zig"); const andr = @import("nt-andr-call.zig"); const tree = @import("ru-andr-tree.zig"); const logz = @import("lo-logz-line.zig");
const CF = .{ .screen = "prof-screen.xml", .stop = "stop", .mins = 1000 };
pub const End = enum { tried, posted, unsure };
pub const Job = struct { ctx: *const ctxz.Ctx, phone: andr.Andr, dirz: []const u8, text: []const u8, medi: []const load.Medi, live: bool, mark: ?*const fn (*anyopaque) anyerror!void = null, hand: *anyopaque = undefined, step: usize = 0, last: []const u8 = "" };
// a human does not tap on a fixed beat
fn pause(job: *Job) void { const conf = job.ctx.conf; var rnd: [4]u8 = undefined; job.ctx.iozz.random(&rnd); const ms = conf.andr_wait_msec + if (conf.andr_wait_msec == 0) 0 else std.mem.readInt(u32, &rnd, .little) % conf.andr_wait_msec; if (ms > 0) std.Io.sleep(job.ctx.iozz, .fromMilliseconds(ms), .awake) catch {}; }
fn look(job: *Job) ![]const tree.Node { const xml = try job.phone.screen() orelse return &.{}; job.last = xml; return tree.parse(job.ctx.allo, xml); }
// poll until the words show at least `need` things, or give up
fn waitFor(job: *Job, wants: []const []const u8, need: usize) ![]const tree.Node { const till = ctxz.nowMs(job.ctx) + @as(i64, job.ctx.conf.andr_find_secs) * CF.mins; while (true) { if (try stopped(job)) return error.Stopped; const found = try tree.hits(job.ctx.allo, try look(job), wants); if (found.len >= need) return found; if (ctxz.nowMs(job.ctx) >= till) return error.ScreenLost; pause(job); } }
fn single(found: []const tree.Node, last: bool) !tree.Node { if (found.len > 1 and !last) return error.ScreenLost; return found[found.len - 1]; }
// a piece of the text the screen dump can show: it may garble emoji (4-byte characters), so cut around them
pub fn probeOf(text: []const u8) []const u8 { var from: usize = 0; var at: usize = 0; while (at <= text.len) { const stop = at == text.len or text[at] == '\n' or text[at] >= 0xF0; if (!stop) { at += 1; continue; } const part = std.mem.trim(u8, text[from..at], " "); if (part.len >= 2) { var end = @min(part.len, 30); while (end < part.len and part[end] & 0xC0 == 0x80) end += 1; return part[0..end]; } at += if (at < text.len and text[at] >= 0xF0) 4 else 1; from = @min(at, text.len); } return ""; }
fn pushAll(job: *Job) !void { const stamp = ctxz.nowMs(job.ctx); var indx = job.medi.len; while (indx > 0) { indx -= 1; const one = job.medi[indx]; const name = try std.fmt.allocPrint(job.ctx.allo, "zp-{d}-{d}.{s}", .{ stamp, indx, one.ext }); try job.phone.push(one.path, job.ctx.conf.andr_dirz, name); pause(job); } }
fn steps(job: *Job) !End { const eql = std.mem.eql; for (job.ctx.conf.diar_steps, 0..) |step, indx| { if (eql(u8, step.need, "medi") and job.medi.len == 0) continue; if (eql(u8, step.need, "text") and job.text.len == 0) continue; job.step = indx + 1; pause(job);
if (eql(u8, step.act, "text")) { if (job.text.len == 0) continue; try job.phone.typeText(job.text); const seen = probeOf(job.text); if (seen.len > 0) _ = try waitFor(job, &.{try std.fmt.allocPrint(job.ctx.allo, "~{s}", .{seen})}, 1); continue; }
if (eql(u8, step.act, "pick")) { const found = try waitFor(job, step.find, job.medi.len); for (found[0..job.medi.len]) |node| { try job.phone.tap(node.x, node.y); pause(job); } continue; }
const node = try single(try waitFor(job, step.find, 1), step.last);
if (!eql(u8, step.act, "post")) { try job.phone.tap(node.x, node.y); continue; }
if (!job.live) return .tried;
if (job.mark) |mark| try mark(job.hand); try job.phone.tap(node.x, node.y);
// posted = the post button is gone from a screen that can be read
const till = ctxz.nowMs(job.ctx) + @as(i64, job.ctx.conf.andr_find_secs) * CF.mins; while (true) { pause(job); const nodes = look(job) catch return .unsure; if (nodes.len > 0 and (try tree.hits(job.ctx.allo, nodes, step.find)).len == 0) return .posted; if (ctxz.nowMs(job.ctx) >= till) return .unsure; } }
return error.BadConfig; }
fn saveScreen(job: *Job) void { if (job.last.len == 0) return; const path = ctxz.joinz(job.ctx, job.dirz, CF.screen) catch return; std.Io.Dir.cwd().writeFile(job.ctx.iozz, .{ .sub_path = path, .data = job.last }) catch {}; }
fn stopped(job: *Job) !bool { return ctxz.have(job.ctx, try ctxz.joinz(job.ctx, job.dirz, CF.stop)); }
pub fn drive(job: *Job) !End { const conf = job.ctx.conf; if (try stopped(job)) return error.Stopped; try job.phone.start(); try job.phone.key("KEYCODE_WAKEUP");
const prev: ?[]const u8 = if (job.text.len > 0) try job.phone.keyboardOn() else null; defer if (prev) |one| job.phone.keyboardOff(one) catch logz.logz("prof", .warn, "keyboard not put back", "the phone still has ADBKeyBoard", "switch it in the phone settings");
try pushAll(job);
try job.phone.stopApp(conf.andr_pkg); try job.phone.openApp(conf.andr_pkg);
const end = steps(job) catch |err3| { if (err3 == error.ScreenLost) { saveScreen(job); logz.logz("prof", .erro, "screen did not match", try std.fmt.allocPrint(job.ctx.allo, "diar_steps step {d}", .{job.step}), "see prof-screen.xml in the partner folder"); } return err3; };
// a rehearsal leaves no draft on screen
if (end == .tried) job.phone.stopApp(conf.andr_pkg) catch {}; return end; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
