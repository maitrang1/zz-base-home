// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: recv: verify one signed delivery, dedupe, save, raise an event row
// Flo: source > body (capped) > timestamp window > signature (any key, any candidate) > delivery id > ledger dupe check > dry-run stops > lock > save body > one ack row = the event
// I/O: Ctxz + body + header lines > one stdout document (act, http), exit 0 ok or dupe, 4 refused; rows in recv-ledg.ndjson, bodies in body/
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const logz = @import("lo-logz-line.zig"); const erro = @import("er-erro-type.zig"); const cfgz = @import("cf-conf-load.zig"); const sign = @import("ru-recv-sign.zig"); const core = @import("ru-recv-ledg.zig"); const file = @import("st-recv-file.zig"); const lock = @import("ru-lock-main.zig");
const Docz = struct { act: []const u8, http: u16, src: []const u8, id: []const u8, evnt: []const u8, hash: []const u8, size: u64, seq: u64, saved: bool };
fn need(opt: ?[]const u8, flag: []const u8) ![]const u8 { return opt orelse erro.usag("missing flag", flag); }
fn ledgGet(ctx2: *ctx3.Ctxz) ![]const core.Row { return core.rowsAll(ctx2.allo, try file.ledgRead(ctx2.allo, ctx2.iozz, ctx2.dirz, ctx2.conf.ledg_byte_maxz)); }
fn rejt(src: []const u8, err: anyerror) anyerror { logz.logz("recv", .warn, "delivery refused", @errorName(err), src); return err; }
fn keysGet(ctx2: *ctx3.Ctxz, src: cfgz.Src) ![]const []const u8 { const name = try cfgz.secrName(src, ctx2.allo); const text = try file.keyRead(ctx2.allo, ctx2.iozz, ctx2.secr, name); const keys = try sign.keysOf(ctx2.allo, text); if (keys.len == 0) return error.NoKey; return keys; }
fn docOut(ctx2: *ctx3.Ctxz, act: []const u8, src: cfgz.Src, idzz: []const u8, hsh: []const u8, size: u64, seq: u64, saved: bool) !void { const docz: Docz = .{ .act = act, .http = 200, .src = src.src_name, .id = idzz, .evnt = src.evnt_name, .hash = hsh, .size = size, .seq = seq, .saved = saved }; const plai = try std.fmt.allocPrint(ctx2.allo, "{s}: {s} {s} seq {d} ({d} bytes)", .{ act, src.src_name, idzz, seq, size }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, docz, plai)); }
fn dupeOut(ctx2: *ctx3.Ctxz, src: cfgz.Src, hit: core.Row) !u8 { try docOut(ctx2, "dupe", src, hit.id, hit.hash, hit.size, hit.seq, false); return 0; }
pub fn runzRecv(ctx2: *ctx3.Ctxz) !u8 { const srcn = try need(ctx2.args.src, "--src"); const src = cfgz.srcFind(ctx2.conf, srcn) orelse return rejt(srcn, error.NoSrc); const body = ctx3.bodyRead(ctx2) catch |err3| return rejt(srcn, err3); const heads = ctx2.args.headz[0..ctx2.args.headn];
const sgnz = sign.headFind(heads, src.sign_head) orelse return rejt(srcn, error.BadSign); const cands = try sign.picks(ctx2.allo, sgnz, src.sign_pref); if (cands.len == 0) return rejt(srcn, error.BadSign);
const tstr = sign.timeText(ctx2.allo, heads, src) catch |err3| return rejt(srcn, err3); if (tstr) |tval| { const tsec = sign.timeSecs(tval) catch |err3| return rejt(srcn, err3); if (!sign.skewOkay(ctx3.nowzMill(ctx2), tsec, ctx2.conf.skew_secs_maxz)) return rejt(srcn, error.Stale); }
const keys = keysGet(ctx2, src) catch |err3| return rejt(srcn, err3); const good = try sign.verify(ctx2.allo, src, keys, cands, tstr orelse "", body); if (!good) return rejt(srcn, error.BadSign);
const idzz = sign.idOf(ctx2.allo, heads, src, body) catch |err3| return rejt(srcn, err3); const hsh = sign.hashHex(body); const hshs: []const u8 = try ctx2.allo.dupe(u8, &hsh); const live = ctx2.args.live;
var rows = try ledgGet(ctx2); if (core.dupeOf(rows, src.src_name, idzz)) |hit| return dupeOut(ctx2, src, hit);
if (!live) { try docOut(ctx2, "dryrun", src, idzz, hshs, body.len, 0, false); return 0; }
var lokz = try lock.take(ctx2.allo, ctx2.iozz, ctx2.dirz); defer lokz.release(); rows = try ledgGet(ctx2); if (core.dupeOf(rows, src.src_name, idzz)) |hit| return dupeOut(ctx2, src, hit);
const rel: []const u8 = if (ctx2.conf.keep_body) try file.bodyPut(ctx2.allo, ctx2.iozz, ctx2.dirz, hshs, body) else ""; const seq = core.nextSeq(rows);
const row: core.Row = .{ .seq = seq, .ts_ms = ctx3.nowzMill(ctx2), .run = ctx2.runz, .src = src.src_name, .id = idzz, .evnt = src.evnt_name, .hash = hshs, .size = body.len, .file = rel, .st = "ack" }; try file.ledgAppend(ctx2.allo, ctx2.iozz, ctx2.dirz, try core.rowzMake(ctx2.allo, row)); try docOut(ctx2, "ack", src, idzz, hshs, body.len, seq, true); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
