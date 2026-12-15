// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pure car summary from its judged photos: the brand and model guess above the bars, the mixed-car flag, text-vs-photo differences, the top 3 covers
// Flo: ok photos > guesses re-checked against today's closed list > best brand (a second strong brand = mixed) > best model of that brand > covers by score
// I/O: car + judged photo rows (caller) > one Look; null when no photo is judged yet; no files
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const src = @import("st-srcz-read.zig"); const st = @import("st-imgs-sqli.zig"); const rule = @import("ru-imgs-rule.zig");
const Vote = struct { name: []const u8, conf: i64 };
fn best(list: []Vote, name: []const u8, conf: i64) void { for (list) |*one| { if (std.mem.eql(u8, one.name, name)) { if (conf > one.conf) one.conf = conf; return; } } }
fn bump(allo: std.mem.Allocator, list: *std.ArrayList(Vote), name: []const u8, conf: i64) !void { for (list.items) |one| { if (std.mem.eql(u8, one.name, name)) { best(list.items, name, conf); return; } } try list.append(allo, .{ .name = name, .conf = conf }); }
fn top(list: []const Vote) ?Vote { var win: ?Vote = null; for (list) |one| { if (win == null or one.conf > win.?.conf) win = one; } return win; }
pub fn lookOf(allo: std.mem.Allocator, car: src.Car, rows: []const st.Row, closed: rule.Closed, conf: cfgz.Conf) !?st.Look { if (rows.len == 0) return null; var out: st.Look = .{ .priv = car.priv, .publ = car.publ, .nphot = @intCast(rows.len) };
var brans: std.ArrayList(Vote) = .empty; const gues = try allo.alloc(rule.Guess, rows.len); for (rows, gues) |row, *dst| { dst.* = .{}; if (!std.mem.eql(u8, row.stat, "ok") or row.bran.len == 0) continue; dst.* = try rule.guessOf(allo, closed, row.bran, row.modl); if (dst.bran.len > 0) try bump(allo, &brans, dst.bran, row.conf); }
if (top(brans.items)) |win| { var mixd = false; for (brans.items) |one| { if (!std.mem.eql(u8, one.name, win.name) and one.conf >= conf.bran_bar) mixd = true; } out.mixd = mixd and win.conf >= conf.bran_bar;
if (!out.mixd and win.conf >= conf.bran_bar) { out.bran = win.name; out.bran_conf = win.conf; var mods: std.ArrayList(Vote) = .empty; for (rows, gues) |row, gus| { if (gus.modl.len > 0 and std.mem.eql(u8, gus.bran, win.name)) try bump(allo, &mods, gus.modl, row.mcon); } if (top(mods.items)) |mod| { if (mod.conf >= conf.modl_bar) { out.modl = mod.name; out.modl_conf = mod.conf; } } } }
if (car.bran.len > 0 and out.bran.len > 0) out.bdif = !try rule.sameName(allo, car.bran, out.bran); if (car.modl.len > 0 and out.modl.len > 0) out.mdif = !try rule.sameName(allo, car.modl, out.modl);
var cov: [3]?st.Row = .{ null, null, null }; for (rows) |row| { if (!std.mem.eql(u8, row.stat, "ok") or !std.mem.eql(u8, row.kind, "exterior") or row.over) continue; var cur: ?st.Row = row; for (&cov) |*slot| { if (cur == null) break; if (slot.* == null) { slot.* = cur; cur = null; } else if (cur.?.scor > slot.*.?.scor) { const old = slot.*; slot.* = cur; cur = old; } } }
if (cov[0]) |one| out.cov1 = one.hash; if (cov[1]) |one| out.cov2 = one.hash; if (cov[2]) |one| out.cov3 = one.hash; return out; }
pub fn sameLook(one: st.Look, two: st.Look) bool { const eq = std.mem.eql; return eq(u8, one.priv, two.priv) and eq(u8, one.publ, two.publ) and eq(u8, one.bran, two.bran) and eq(u8, one.modl, two.modl) and one.bran_conf == two.bran_conf and one.modl_conf == two.modl_conf and one.bdif == two.bdif and one.mdif == two.mdif and one.mixd == two.mixd and eq(u8, one.cov1, two.cov1) and eq(u8, one.cov2, two.cov2) and eq(u8, one.cov3, two.cov3) and one.nphot == two.nphot; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
