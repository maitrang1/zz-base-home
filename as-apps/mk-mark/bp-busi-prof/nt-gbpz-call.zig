// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Google Business Profile adapter: create one local post
// Flo: get access token > POST localPosts once, never retried > map the answer to okay, fail or unsure
// I/O: Vctx + Loca + JSON body (caller) > Resu; 401 403 429 set halt, 5xx and timeouts are unsure
// ===================================================================
const std = @import("std"); const base = @import("nt-vend-base.zig"); const http = @import("nt-http-clie.zig"); const toke = @import("nt-gbpz-toke.zig"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .ctyp = "application/json", .msgz = 160 };
const Back = struct { name: []const u8 = "" };
const Erro = struct { @"error": struct { message: []const u8 = "" } = .{} };
fn cutOf(allo: std.mem.Allocator, body: []const u8, code: u16) []const u8 { const erro = std.json.parseFromSliceLeaky(Erro, allo, body, .{ .ignore_unknown_fields = true, .allocate = .alloc_always }) catch return std.fmt.allocPrint(allo, "http {d}", .{code}) catch "http error"; const text = erro.@"error".message; const cutz = text[0..@min(text.len, CF.msgz)]; const outp = allo.dupe(u8, cutz) catch return "http error"; for (outp) |*chrz| { if (chrz.* < 32 or chrz.* == 127) chrz.* = ' '; } return std.fmt.allocPrint(allo, "http {d} {s}", .{ code, outp }) catch "http error"; }
pub fn post(vctx: base.Vctx, loca: cfgz.Loca, body: []const u8) base.Resu { const allo = vctx.allo; const auth = toke.tokeGet(vctx) catch |err3| return switch (err3) { error.NeedSecr => base.failOf("secr", "oauth.json missing or incomplete", true), error.Unauth => base.failOf("auth", "Google refused the refresh token", true), else => base.failOf("toke", @errorName(err3), true) };
const url = std.fmt.allocPrint(allo, "{s}/v4/{s}/{s}/localPosts", .{ vctx.conf.gbpz_apiz_urlz, loca.acct, loca.loca }) catch return base.failOf("memo", "out of memory", false);
const resp = http.request(vctx.gpaz, vctx.iozz, .POST, url, &.{}, CF.ctyp, body, auth, vctx.conf.time_secs * 1000) catch |err3| { if (err3 == error.BadReply) return base.failOf("urlz", "gbpz_apiz_urlz is not a valid URL", true); return base.unsuOf("neto", @errorName(err3)); };
defer vctx.gpaz.free(resp.body); if (resp.code == 401 or resp.code == 403 or resp.code == 429) return base.failOf(if (resp.code == 429) "rate" else "auth", cutOf(allo, resp.body, resp.code), true); if (resp.code >= 400 and resp.code < 500) return base.failOf("clnt", cutOf(allo, resp.body, resp.code), false); if (resp.code < 200 or resp.code >= 300) return base.unsuOf("serv", cutOf(allo, resp.body, resp.code));
const back = std.json.parseFromSliceLeaky(Back, allo, resp.body, .{ .ignore_unknown_fields = true, .allocate = .alloc_always }) catch return base.unsuOf("repl", "answer is not JSON"); if (back.name.len == 0) return base.unsuOf("repl", "answer has no post name"); return base.okayOf(back.name); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
