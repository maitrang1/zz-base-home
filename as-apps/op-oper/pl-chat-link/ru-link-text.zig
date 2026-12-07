// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Chat message text from a template: order, amount, link
// Flo: pick template by state > format amount with thousand dots + unit > fill {order} {amount} {url} in one pass
// I/O: Conf + order values (caller) > message text (arena owned); empty for states with no message
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
pub fn amntText(allo: std.mem.Allocator, amnt: i64, unit: []const u8) ![]const u8 { const digs = try std.fmt.allocPrint(allo, "{d}", .{@abs(amnt)}); var outp: std.ArrayList(u8) = .empty; if (amnt < 0) try outp.append(allo, '-'); for (digs, 0..) |chrz, indx| { if (indx > 0 and (digs.len - indx) % 3 == 0) try outp.append(allo, '.'); try outp.append(allo, chrz); } try outp.appendSlice(allo, unit); return outp.items; }
pub fn fill(allo: std.mem.Allocator, tmpl: []const u8, ordr: []const u8, amnt: []const u8, urlz: []const u8) ![]const u8 { const HOLE = [_][]const u8{ "{order}", "{amount}", "{url}" }; const valu = [_][]const u8{ ordr, amnt, urlz }; var outp: std.ArrayList(u8) = .empty; var indx: usize = 0; outr: while (indx < tmpl.len) { for (HOLE, valu) |hole, fild| { if (std.mem.startsWith(u8, tmpl[indx..], hole)) { try outp.appendSlice(allo, fild); indx += hole.len; continue :outr; } } try outp.append(allo, tmpl[indx]); indx += 1; } return outp.items; }
pub fn textFor(allo: std.mem.Allocator, conf: cfgz.Conf, stat: []const u8, ordr: []const u8, amnt: i64, urlz: []const u8) ![]const u8 { const tmpl: []const u8 = if (std.mem.eql(u8, stat, "link")) conf.text_link_tmpl else if (std.mem.eql(u8, stat, "paid")) conf.text_paid_tmpl else if (std.mem.eql(u8, stat, "canc")) conf.text_canc_tmpl else if (std.mem.eql(u8, stat, "expd")) conf.text_expd_tmpl else return ""; return fill(allo, tmpl, ordr, try amntText(allo, amnt, conf.amnt_unit), urlz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
