// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: ask: a job puts one raw action in the queue for a human yes or no
// Flo: kind > job name, note, key > raw action (capped) > sha256 > same job + key = same ask (or key_clash) > dry-run stops > lock > re-check > new id > save action > one ask row with its deadline
// I/O: Ctxz + raw action bytes > one stdout document (act, id, until_ms), exit 0 or 4; rows in queu-ledg.ndjson, actions in body/
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const logz = @import("lo-logz-line.zig"); const erro = @import("er-erro-type.zig"); const cfgz = @import("cf-conf-load.zig"); const core = @import("ru-queu-core.zig"); const file = @import("st-queu-file.zig"); const lock = @import("ru-lock-main.zig");
const CF = .{ .tryz = 8 };
const Docz = struct { act: []const u8, id: []const u8, kind: []const u8, from: []const u8, hash: []const u8, size: u64, until_ms: i64, seq: u64, saved: bool };
fn rejt(what: []const u8, err: anyerror) anyerror { logz.logz("ask", .warn, what, @errorName(err), ""); return err; }
fn docOut(ctx2: *ctx3.Ctxz, docz: Docz) !void { var buff: [32]u8 = undefined; const plai = try std.fmt.allocPrint(ctx2.allo, "{s}: {s} {s} from {s} until {s} seq {d} ({d} bytes, sha256 {s})", .{ docz.act, if (docz.id.len > 0) docz.id else "(new id on --live)", docz.kind, docz.from, core.isoOf(&buff, docz.until_ms), docz.seq, docz.size, docz.hash[0..12] }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, docz, plai)); }
fn sameOut(ctx2: *ctx3.Ctxz, hit: core.Item, kind: []const u8, hash: []const u8) !u8 { if (!std.mem.eql(u8, hit.ask.hash, hash) or !std.mem.eql(u8, hit.ask.kind, kind)) return rejt(hit.ask.id, error.KeyClash); try docOut(ctx2, .{ .act = "same", .id = hit.ask.id, .kind = hit.ask.kind, .from = hit.ask.from, .hash = hit.ask.hash, .size = hit.ask.size, .until_ms = hit.ask.until_ms, .seq = hit.ask.seq, .saved = false }); return 0; }
fn idNew(ctx2: *ctx3.Ctxz, items: []const core.Item) ![]const u8 { var tryz: u32 = 0; while (tryz < CF.tryz) : (tryz += 1) { var rnd: [6]u8 = undefined; ctx2.iozz.random(&rnd); const idzz = core.idMake(rnd); if (core.findId(items, &idzz) == null) return ctx2.allo.dupe(u8, &idzz); } return error.LedgerBad; }
pub fn runzAskz(ctx2: *ctx3.Ctxz) !u8 { const kndn = try ctx3.need(ctx2.args.kind, "--kind"); const kind = cfgz.kindFind(ctx2.conf, kndn) orelse return rejt(kndn, error.NoKind); const from = try ctx3.nameGet(ctx2.args.from, "--from"); const note = try ctx3.noteGet(ctx2); const key = ctx2.args.key orelse ""; if (ctx2.args.key != null and !core.keyOkay(key)) return erro.usag("bad --key (1-64 of A-Z a-z 0-9 _ . : @ + -)", key);
const body = ctx3.bodyRead(ctx2) catch |err3| return rejt(from, err3); const hsh = core.hashHex(body); const hshs: []const u8 = try ctx2.allo.dupe(u8, &hsh); const ttlm: i64 = @as(i64, kind.ttl_secs) * 1000;
var ledg = try ctx3.ledgGet(ctx2); if (core.findKey(ledg.items, from, key)) |hit| return sameOut(ctx2, hit, kndn, hshs);
if (!ctx2.args.live) { try docOut(ctx2, .{ .act = "dryrun", .id = "", .kind = kndn, .from = from, .hash = hshs, .size = body.len, .until_ms = ctx3.nowzMill(ctx2) + ttlm, .seq = 0, .saved = false }); return 0; }
var lokz = try lock.take(ctx2.allo, ctx2.iozz, ctx2.dirz); defer lokz.release(); ledg = try ctx3.ledgGet(ctx2); if (core.findKey(ledg.items, from, key)) |hit| return sameOut(ctx2, hit, kndn, hshs);
const idzz = try idNew(ctx2, ledg.items); const rel = try file.bodyPut(ctx2.allo, ctx2.iozz, ctx2.dirz, hshs, body); const nowz = ctx3.nowzMill(ctx2); const seq: u64 = ledg.rows.len + 1;
const row: core.Row = .{ .seq = seq, .ts_ms = nowz, .run = ctx2.runz, .act = "ask", .id = idzz, .kind = kndn, .from = from, .hash = hshs, .size = body.len, .file = rel, .until_ms = nowz + ttlm, .note = note, .key = key }; try file.ledgAppend(ctx2.allo, ctx2.iozz, ctx2.dirz, try core.rowzMake(ctx2.allo, row));
try docOut(ctx2, .{ .act = "ask", .id = idzz, .kind = kndn, .from = from, .hash = hshs, .size = body.len, .until_ms = row.until_ms, .seq = seq, .saved = true }); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
