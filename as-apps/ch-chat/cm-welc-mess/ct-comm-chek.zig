// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: chek command: test every template against today's limits
// Flo: page all templates > run the full template check on each > flag channels with no * default > print findings > exit 3 on any
// I/O: Ctxz (caller) > stdout lines or one JSON document, exit 0 clean / 3 findings
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const tmpl = @import("st-welc-tmpl.zig"); const vali = @import("ru-welc-vali.zig"); const erro = @import("er-erro-type.zig");
const Find = struct { tagz: []const u8, chan: []const u8, lang: []const u8, code: []const u8, msg: []const u8 };
const Repo = struct { checked: i64, findings: []const Find };
fn addz(ctx2: *ctx3.Ctxz, lisz: *std.ArrayList(Find), tagz: []const u8, chan: []const u8, lang: []const u8, err: anyerror) !void { const mesg = erro.mesg(err); try lisz.append(ctx2.allo, .{ .tagz = tagz, .chan = chan, .lang = lang, .code = @errorName(err), .msg = try std.fmt.allocPrint(ctx2.allo, "{s} - {s}; fix: {s}", .{ mesg.what, mesg.whyz, mesg.fixz }) }); }
fn dflzHave(rows: []const tmpl.Tmpl, chan: []const u8, lang: []const u8) bool { for (rows) |rowz| { if (std.mem.eql(u8, rowz.chan, chan) and std.mem.eql(u8, rowz.tagz, "*") and std.mem.eql(u8, rowz.lang, lang) and std.mem.eql(u8, rowz.stat, "active")) return true; } return false; }
pub fn runzChek(ctx2: *ctx3.Ctxz) !u8 { var rows: std.ArrayList(tmpl.Tmpl) = .empty; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); const pagz: i64 = ctx2.conf.list_rows_maxz; var skip: i64 = 0; while (true) { const gotz = try tmpl.listPage(&dbzz, ctx2.allo, "", "", skip, pagz); try rows.appendSlice(ctx2.allo, gotz); if (gotz.len < pagz) break; skip += pagz; } }
var lisz: std.ArrayList(Find) = .empty; for (rows.items) |rowz| { vali.tmplChek(ctx2.allo, ctx2.conf, rowz.tagz, rowz.chan, rowz.lang, rowz.body, rowz.repl, rowz.stat) catch |err3| try addz(ctx2, &lisz, rowz.tagz, rowz.chan, rowz.lang, err3); }
for ([_][]const u8{ "msgr", "zalo", "site" }) |chan| { var have = false; for (rows.items) |rowz| { if (std.mem.eql(u8, rowz.chan, chan) and std.mem.eql(u8, rowz.stat, "active")) have = true; } if (have and !dflzHave(rows.items, chan, ctx2.conf.lang_dflt)) try addz(ctx2, &lisz, "*", chan, ctx2.conf.lang_dflt, error.NoTmpl); }
const repo: Repo = .{ .checked = @intCast(rows.items.len), .findings = lisz.items }; if (ctx2.args.json) { try ctx3.outz(ctx2, try std.json.Stringify.valueAlloc(ctx2.allo, repo, .{})); return if (lisz.items.len == 0) 0 else 3; } for (lisz.items) |one| try ctx3.outz(ctx2, try std.fmt.allocPrint(ctx2.allo, "{s} | {s} | {s} | {s}", .{ one.tagz, one.chan, one.lang, one.msg })); try ctx3.outz(ctx2, try std.fmt.allocPrint(ctx2.allo, "checked {d} template(s), {d} finding(s)", .{ rows.items.len, lisz.items.len })); return if (lisz.items.len == 0) 0 else 3; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
