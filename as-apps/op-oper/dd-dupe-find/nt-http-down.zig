// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One HTTP GET into memory with a hard deadline: a worker thread does the call, the caller waits up to the timeout and walks away if it runs over
// Flo: job (owned copies) > worker: request (no auto redirect) > head (code, type, Location) > body into memory up to the byte cap > done flag; caller polls > Resp or Timeout
// I/O: Req{ url, user agent, timeout ms, byte cap } > Resp{ code, body (smp_allocator, free with bodyFree), ctyp, Location } | Timeout NetFail TooBig BodyCut BadUrl
// ===================================================================
const std = @import("std"); const http = std.http;
const CF = .{ .redb = 8192, .trnb = 16384, .chnk = 65536, .poll = 15, .ctyp = 120, .loca = 2048 };
pub const Req = struct { url: []const u8, agen: []const u8 = "", mill: u32, maxb: u64 };
pub const Resp = struct { code: u16, body: []u8 = &.{}, ctyp: [CF.ctyp]u8 = undefined, ctyn: usize = 0, loca: [CF.loca]u8 = undefined, locn: usize = 0, pub fn locaOf(self: *const Resp) []const u8 { return self.loca[0..self.locn]; } pub fn ctypOf(self: *const Resp) []const u8 { return self.ctyp[0..self.ctyn]; } };
const gpa = std.heap.smp_allocator;
pub fn bodyFree(resp: *Resp) void { if (resp.body.len > 0) gpa.free(resp.body); resp.body = &.{}; }
const Job = struct { iozz: std.Io, url: []u8, agen: []u8, maxb: u64, stat: std.atomic.Value(u8) = .init(0), resz: anyerror!Resp = error.Timeout,
fn release(self: *Job) void { gpa.free(self.url); gpa.free(self.agen); gpa.destroy(self); } };
fn bodyDo(job: *Job, rdrz: *std.Io.Reader, resp: *Resp) !void { var outp: std.ArrayList(u8) = .empty; errdefer outp.deinit(gpa); var chnk: [CF.chnk]u8 = undefined;
while (true) { if (job.stat.load(.acquire) == 2) return error.Timeout; const lenz = rdrz.readSliceShort(&chnk) catch return error.BodyCut; if (lenz == 0) break; if (outp.items.len + lenz > job.maxb) return error.TooBig; try outp.appendSlice(gpa, chnk[0..lenz]); if (lenz < chnk.len) break; } resp.body = try outp.toOwnedSlice(gpa); }
fn dozz(job: *Job) !Resp { var clnt: http.Client = .{ .allocator = gpa, .io = job.iozz }; defer clnt.deinit(); const uric = std.Uri.parse(job.url) catch return error.BadUrl; var req2 = clnt.request(.GET, uric, .{ .keep_alive = false, .redirect_behavior = .unhandled, .headers = .{ .user_agent = if (job.agen.len > 0) .{ .override = job.agen } else .default } }) catch return error.NetFail; defer req2.deinit();
req2.sendBodiless() catch return error.NetFail; var redb: [CF.redb]u8 = undefined; var resp = req2.receiveHead(&redb) catch return error.NetFail; var outp: Resp = .{ .code = @backingInt(resp.head.status) }; if (resp.head.content_type) |ctyp| { outp.ctyn = @min(ctyp.len, CF.ctyp); @memcpy(outp.ctyp[0..outp.ctyn], ctyp[0..outp.ctyn]); } if (outp.code >= 300 and outp.code < 400) { if (resp.head.location) |loca| { if (loca.len <= CF.loca) { outp.locn = loca.len; @memcpy(outp.loca[0..loca.len], loca); } } } if (outp.code < 200 or outp.code >= 300) return outp; if (resp.head.content_length) |clen| { if (clen > job.maxb) return error.TooBig; }
var trnb: [CF.trnb]u8 = undefined; var winb: [std.compress.flate.max_window_len]u8 = undefined; var deco: http.Decompress = undefined; const rdrz = resp.readerDecompressing(&trnb, &deco, &winb); try bodyDo(job, rdrz, &outp); return outp; }
// live workers, abandoned ones included: a test waits for 0 before its I/O goes away (the exe just exits)
var live = std.atomic.Value(u32).init(0);
// an abandoned worker frees its own body and job
fn work(job: *Job) void { defer _ = live.fetchSub(1, .acq_rel); job.resz = dozz(job); if (job.stat.cmpxchgStrong(0, 1, .acq_rel, .acquire) != null) { if (job.resz) |*resp| bodyFree(resp) else |_| {} job.release(); } }
pub fn waitIdle(iozz: std.Io, mill: u32) void { const endz = std.Io.Clock.awake.now(iozz).toMilliseconds() + mill; while (live.load(.acquire) > 0 and std.Io.Clock.awake.now(iozz).toMilliseconds() < endz) std.Thread.yield() catch {}; }
// the errdefers live here only: once the worker runs, the job is freed by whoever comes last (never by an errdefer on Timeout)
fn jobMake(iozz: std.Io, req: Req) !*Job { const job = try gpa.create(Job); errdefer gpa.destroy(job); const url = try gpa.dupe(u8, req.url); errdefer gpa.free(url); const agen = try gpa.dupe(u8, req.agen); job.* = .{ .iozz = iozz, .url = url, .agen = agen, .maxb = req.maxb }; return job; }
pub fn down(iozz: std.Io, req: Req) !Resp { const job = try jobMake(iozz, req);
_ = live.fetchAdd(1, .acq_rel); const thrd = std.Thread.spawn(.{}, work, .{job}) catch { _ = live.fetchSub(1, .acq_rel); job.release(); return error.NetFail; }; thrd.detach(); var waited: u32 = 0; while (job.stat.load(.acquire) != 1) { if (waited >= req.mill) { if (job.stat.cmpxchgStrong(0, 2, .acq_rel, .acquire) == null) return error.Timeout; break; } std.Io.sleep(iozz, .fromMilliseconds(CF.poll), .awake) catch {}; waited += CF.poll; }
const outp = job.resz; job.release(); return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
