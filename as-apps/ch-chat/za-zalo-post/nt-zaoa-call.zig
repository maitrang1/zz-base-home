// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Zalo OA calls: token refresh and one POST with deadline
// Flo: token file > refresh when old (save before use) > POST in a thread > deadline
// I/O: partner secrets file + Conf > access token; URL + body > status + reply
// ===================================================================
const std = @import("std"); const ctxz = @import("ct-ctrl-ctxz.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .file = "au-zaoa-tokn.json", .maxz = 65536, .marg = 60000, .poll = 20 };
const gpa = std.heap.smp_allocator;
pub const Resp = struct { code: u16, body: []const u8 };
pub const Tokn = struct { app_id: []const u8 = "", secret_key: []const u8 = "", refresh_token: []const u8 = "", access_token: []const u8 = "", expires_at: i64 = 0 };
pub fn tokenPath(ctx: *const ctxz.Ctx, iden: []const u8) ![]const u8 { const root = pexp.pathExpa(ctx.allo, ctx.home, ctx.conf.secr_dirz) catch return error.BadConfig; return std.fs.path.join(ctx.allo, &.{ root, iden, CF.file }); }
const Job = struct { iozz: std.Io, url: []const u8, body: []const u8, heads: []const std.http.Header, ctyp: []const u8, done: std.atomic.Value(bool) = .init(false), resz: anyerror!Resp = error.Unsure };
fn fetch(job: *Job) !Resp { var clnt: std.http.Client = .{ .allocator = gpa, .io = job.iozz }; defer clnt.deinit(); var sink: std.Io.Writer.Allocating = .init(gpa); const got = try clnt.fetch(.{ .location = .{ .url = job.url }, .method = .POST, .payload = job.body, .keep_alive = false, .redirect_behavior = .unhandled, .headers = .{ .content_type = .{ .override = job.ctyp } }, .extra_headers = job.heads, .response_writer = &sink.writer }); return .{ .code = @backingInt(got.status), .body = sink.written() }; }
fn work(job: *Job) void { job.resz = fetch(job); job.done.store(true, .release); }
// a call that misses the deadline keeps its memory: the process ends right after
pub fn post(iozz: std.Io, url: []const u8, ctyp: []const u8, heads: []const std.http.Header, body: []const u8, secs: u32) !Resp { const job = try gpa.create(Job); job.* = .{ .iozz = iozz, .url = try gpa.dupe(u8, url), .body = try gpa.dupe(u8, body), .heads = heads, .ctyp = ctyp }; const thrd = try std.Thread.spawn(.{}, work, .{job}); thrd.detach(); var waited: u64 = 0; while (!job.done.load(.acquire)) { if (waited >= @as(u64, secs) * 1000) return error.Unsure; std.Io.sleep(iozz, .fromMilliseconds(CF.poll), .awake) catch {}; waited += CF.poll; } const got = job.resz; gpa.free(job.url); gpa.free(job.body); gpa.destroy(job); return got; }
fn enc(allo: std.mem.Allocator, out: *std.ArrayList(u8), text: []const u8) !void { for (text) |chr| { if (std.ascii.isAlphanumeric(chr) or chr == '-' or chr == '_' or chr == '.' or chr == '~') { try out.append(allo, chr); } else try out.print(allo, "%{X:0>2}", .{chr}); } }
fn save(ctx: *const ctxz.Ctx, path: []const u8, tokn: Tokn) !void { const part = try std.fmt.allocPrint(ctx.allo, "{s}.part", .{path}); const dirz = std.Io.Dir.cwd(); try dirz.writeFile(ctx.iozz, .{ .sub_path = part, .data = try std.json.Stringify.valueAlloc(ctx.allo, tokn, .{}) }); try dirz.rename(part, dirz, path, ctx.iozz); }
// the refresh token works once: the new pair is on disk before anything uses it
pub fn access(ctx: *const ctxz.Ctx, iden: []const u8) ![]const u8 { const path = try tokenPath(ctx, iden); const byte = std.Io.Dir.cwd().readFileAlloc(ctx.iozz, path, ctx.allo, .limited(CF.maxz)) catch return error.NoToken; var tokn = std.json.parseFromSliceLeaky(Tokn, ctx.allo, byte, .{ .allocate = .alloc_always, .ignore_unknown_fields = true }) catch return error.NoToken; const now = ctxz.nowMs(ctx); if (tokn.access_token.len > 0 and now < tokn.expires_at - CF.marg) return tokn.access_token;
if (tokn.app_id.len == 0 or tokn.secret_key.len == 0 or tokn.refresh_token.len == 0) return error.NoToken; var form: std.ArrayList(u8) = .empty; try form.appendSlice(ctx.allo, "grant_type=refresh_token&app_id="); try enc(ctx.allo, &form, tokn.app_id); try form.appendSlice(ctx.allo, "&refresh_token="); try enc(ctx.allo, &form, tokn.refresh_token);
const got = post(ctx.iozz, ctx.conf.zaoa_tokn_urlz, "application/x-www-form-urlencoded", &.{.{ .name = "secret_key", .value = tokn.secret_key }}, form.items, ctx.conf.zaoa_tmoz_secs) catch return error.OaAuth;
const Repl = struct { access_token: []const u8 = "", refresh_token: []const u8 = "", expires_in: std.json.Value = .null }; const repl = std.json.parseFromSliceLeaky(Repl, ctx.allo, got.body, .{ .allocate = .alloc_always, .ignore_unknown_fields = true }) catch return error.OaAuth; if (got.code != 200 or repl.access_token.len == 0 or repl.refresh_token.len == 0) return error.OaAuth;
const life: i64 = switch (repl.expires_in) { .integer => |num| num, .string => |txt| std.fmt.parseInt(i64, txt, 10) catch 3600, else => 3600 }; tokn.access_token = repl.access_token; tokn.refresh_token = repl.refresh_token; tokn.expires_at = now +| (std.math.clamp(life, 0, 31536000) * 1000); try save(ctx, path, tokn); return tokn.access_token; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
