// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read (read-only) the seller's own words of each car: newest post > its bundle's text messages > their text, all from the joined DB
// Flo: pm_sigh: live post per product, newest first > pb_bund_mess (no media, no recalled) joined to zalo_mess.text
// I/O: DB path > Post rows and message texts (arena owned); NoData when the file is missing, DataSchema when a table or column is not there
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const read = @import("st-srcz-read.zig");
pub const Post = struct { priv: []const u8, bund: []const u8 };
const SQ = .{ .post = "SELECT prod_priv, bund_iden FROM pm_sigh WHERE here = 1 ORDER BY time_last DESC, bund_iden;", .text = "SELECT m.text FROM pb_bund_mess b JOIN zalo_mess m ON m.acct = b.acct AND m.thre_iden = b.thre_iden AND m.mess_iden = b.mess_iden WHERE b.bund_iden = ?1 AND b.kind <> 'medi' AND b.recl = 0 ORDER BY b.time_sent, b.rowi;" };
// one row per product, the newest post first
pub fn postList(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8) ![]const Post { var db = try read.dbRo(iozz, path); defer db.close(); var stm = db.prep(SQ.post) catch return error.DataSchema; defer stm.fini(); var seen: std.StringHashMapUnmanaged(void) = .empty; var outp: std.ArrayList(Post) = .empty; while (try stm.step()) { const priv = try allo.dupe(u8, stm.colText(0)); if ((try seen.getOrPut(allo, priv)).found_existing) continue; try outp.append(allo, .{ .priv = priv, .bund = try allo.dupe(u8, stm.colText(1)) }); } return outp.items; }
pub const Chat = struct { dbzz: sq.Db,
pub fn open(iozz: std.Io, path: [:0]const u8) !Chat { return .{ .dbzz = try read.dbRo(iozz, path) }; }
pub fn close(self: *Chat) void { self.dbzz.close(); }
// the non-empty texts of one bundle, in the order sent
pub fn texts(self: *Chat, allo: std.mem.Allocator, iden: []const u8) ![]const []const u8 { var stm = self.dbzz.prep(SQ.text) catch return error.DataSchema; defer stm.fini(); try stm.bindText(1, iden); var outp: std.ArrayList([]const u8) = .empty; while (try stm.step()) { const text = try allo.dupe(u8, std.mem.trim(u8, stm.colText(0), " \r\n\t")); if (text.len > 0) try outp.append(allo, text); } return outp.items; } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
