// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One GET of a media link into a temp file, with a hard deadline, a size cap and sha256 while streaming (low RAM: never the whole body in memory)
// Flo: copy inputs > worker thread: request (no redirects, no keep-alive) > status + headers (3xx: Location kept for the caller) > 2xx: stream body to the file, hash, count, cap > close file > main waits to the deadline > Resp or Timeout (an abandoned worker cleans up alone)
// I/O: Req{ url, temp path, user agent, timeout ms, byte cap } > Resp{ code, byte, hash, ctyp, head bytes } | Timeout NetFail TooBig BodyCut BadUrl
// ===================================================================
const std = @import("std"); const http = std.http; const Sha = std.crypto.hash.sha2.Sha256;
const CF = .{ .redb = 8192, .trnb = 16384, .chnk = 65536, .poll = 15, .head = 64, .ctyp = 120, .loca = 2048 };
pub const Req = struct { url: []const u8, path: []const u8, agen: []const u8 = "", mill: u32, maxb: u64 };
pub const Resp = struct { code: u16, byte: u64 = 0, hash: [32]u8 = @splat(0), ctyp: [CF.ctyp]u8 = undefined, ctyn: usize = 0, head: [CF.head]u8 = undefined, hedn: usize = 0, loca: [CF.loca]u8 = undefined, locn: usize = 0, pub fn locaOf(self: *const Resp) []const u8 { return self.loca[0..self.locn]; } pub fn ctypOf(self: *const Resp) []const u8 { return self.ctyp[0..self.ctyn]; } pub fn headOf(self: *const Resp) []const u8 { return self.head[0..self.hedn]; } };
const gpa = std.heap.smp_allocator;
const Job = struct { iozz: std.Io, url: []u8, path: []u8, agen: []u8, maxb: u64, stat: std.atomic.Value(u8) = .init(0), resz: anyerror!Resp = error.Timeout,
fn release(self: *Job) void { gpa.free(self.url); gpa.free(self.path); gpa.free(self.agen); gpa.destroy(self); } };
fn bodyDo(job: *Job, rdrz: *std.Io.Reader, resp: *Resp) !void { const file = try std.Io.Dir.cwd().createFile(job.iozz, job.path, .{ .truncate = true }); defer file.close(job.iozz); var wbuf: [CF.chnk]u8 = undefined; var wrtr = file.writer(job.iozz, &wbuf); var shaz = Sha.init(.{}); var chnk: [CF.chnk]u8 = undefined;
while (true) { if (job.stat.load(.acquire) == 2) return error.Timeout; const lenz = rdrz.readSliceShort(&chnk) catch return error.BodyCut; if (lenz == 0) break; if (resp.byte + lenz > job.maxb) return error.TooBig; if (resp.hedn < CF.head) { const take = @min(CF.head - resp.hedn, lenz); @memcpy(resp.head[resp.hedn .. resp.hedn + take], chnk[0..take]); resp.hedn += take; } shaz.update(chnk[0..lenz]); try wrtr.interface.writeAll(chnk[0..lenz]); resp.byte += lenz; if (lenz < chnk.len) break; }
try wrtr.interface.flush(); shaz.final(&resp.hash); }
fn dozz(job: *Job) !Resp { var clnt: http.Client = .{ .allocator = gpa, .io = job.iozz }; defer clnt.deinit(); const uric = std.Uri.parse(job.url) catch return error.BadUrl; var req2 = clnt.request(.GET, uric, .{ .keep_alive = false, .redirect_behavior = .unhandled, .headers = .{ .user_agent = if (job.agen.len > 0) .{ .override = job.agen } else .default } }) catch return error.NetFail; defer req2.deinit();
req2.sendBodiless() catch return error.NetFail; var redb: [CF.redb]u8 = undefined; var resp = req2.receiveHead(&redb) catch return error.NetFail; var outp: Resp = .{ .code = @backingInt(resp.head.status) }; if (resp.head.content_type) |ctyp| { outp.ctyn = @min(ctyp.len, CF.ctyp); @memcpy(outp.ctyp[0..outp.ctyn], ctyp[0..outp.ctyn]); } if (outp.code >= 300 and outp.code < 400) { if (resp.head.location) |loca| { if (loca.len <= CF.loca) { outp.locn = loca.len; @memcpy(outp.loca[0..loca.len], loca); } } } if (outp.code < 200 or outp.code >= 300) return outp; if (resp.head.content_length) |clen| { if (clen > job.maxb) return error.TooBig; }
var trnb: [CF.trnb]u8 = undefined; var winb: [std.compress.flate.max_window_len]u8 = undefined; var deco: http.Decompress = undefined; const rdrz = resp.readerDecompressing(&trnb, &deco, &winb); try bodyDo(job, rdrz, &outp); return outp; }
// live workers, abandoned ones included: a test waits for 0 before its I/O goes away (the exe just exits)
var live = std.atomic.Value(u32).init(0);
fn work(job: *Job) void { defer _ = live.fetchSub(1, .acq_rel); job.resz = dozz(job); if (job.stat.cmpxchgStrong(0, 1, .acq_rel, .acquire) != null) job.release(); }
pub fn waitIdle(iozz: std.Io, mill: u32) void { const endz = std.Io.Clock.awake.now(iozz).toMilliseconds() + mill; while (live.load(.acquire) > 0 and std.Io.Clock.awake.now(iozz).toMilliseconds() < endz) std.Thread.yield() catch {}; }
// the errdefers live here only: once the worker runs, the job is freed by whoever comes last (never by an errdefer on Timeout)
fn jobMake(iozz: std.Io, req: Req) !*Job { const job = try gpa.create(Job); errdefer gpa.destroy(job); const url = try gpa.dupe(u8, req.url); errdefer gpa.free(url); const path = try gpa.dupe(u8, req.path); errdefer gpa.free(path); const agen = try gpa.dupe(u8, req.agen); job.* = .{ .iozz = iozz, .url = url, .path = path, .agen = agen, .maxb = req.maxb }; return job; }
pub fn down(iozz: std.Io, req: Req) !Resp { const job = try jobMake(iozz, req);
_ = live.fetchAdd(1, .acq_rel); const thrd = std.Thread.spawn(.{}, work, .{job}) catch { _ = live.fetchSub(1, .acq_rel); job.release(); return error.NetFail; }; thrd.detach(); var waited: u32 = 0; while (job.stat.load(.acquire) != 1) { if (waited >= req.mill) { if (job.stat.cmpxchgStrong(0, 2, .acq_rel, .acquire) == null) return error.Timeout; break; } std.Io.sleep(iozz, .fromMilliseconds(CF.poll), .awake) catch {}; waited += CF.poll; }
const outp = job.resz; job.release(); return outp; }
// lowercase hex of a sha256
pub fn hexOf(hash: [32]u8) [64]u8 { return std.fmt.bytesToHex(hash, .lower); }
// re-read a saved file and hash it: the temp file must hold exactly what was streamed
pub fn hashFile(iozz: std.Io, path: []const u8) !struct { hash: [32]u8, byte: u64 } { const file = try std.Io.Dir.cwd().openFile(iozz, path, .{}); defer file.close(iozz); var rbuf: [CF.chnk]u8 = undefined; var rdr3 = file.reader(iozz, &rbuf); var shaz = Sha.init(.{}); var byte: u64 = 0; var chnk: [CF.chnk]u8 = undefined; while (true) { const lenz = rdr3.interface.readSliceShort(&chnk) catch return error.ReadFailed; if (lenz == 0) break; shaz.update(chnk[0..lenz]); byte += lenz; } var hash: [32]u8 = undefined; shaz.final(&hash); return .{ .hash = hash, .byte = byte }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
