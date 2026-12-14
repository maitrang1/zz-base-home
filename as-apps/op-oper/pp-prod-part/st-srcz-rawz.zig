// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read (read-only) the seller's own words of each car: newest post (pm) > its bundle's text messages (pb) > their text (za)
// Flo: pm sigh: live post per product, newest first > pb bund_mess (no media, no recalled) > za mess.text
// I/O: three DB paths > Post rows and message texts (arena owned); No* when a file is missing, *Schema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
pub const Post = struct { priv: []const u8, bund: []const u8 };
const SQ = .{ .post = "SELECT prod_priv, bund_iden FROM sigh WHERE here = 1 ORDER BY time_last DESC, bund_iden;", .memb = "SELECT acct, thre_iden, mess_iden FROM bund_mess WHERE bund_iden = ?1 AND kind <> 'medi' AND recl = 0 ORDER BY time_sent, rowi;", .text = "SELECT text FROM mess WHERE acct = ?1 AND thre_iden = ?2 AND mess_iden = ?3;" };
fn dbRo(iozz: std.Io, path: [:0]const u8, miss: anyerror, badz: anyerror) !sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return miss; return sq.Db.openRo(path) catch return badz; }
// one row per product, the newest post first
pub fn postList(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8) ![]const Post { var db = try dbRo(iozz, path, error.NoPm, error.PmSchema); defer db.close(); var stm = db.prep(SQ.post) catch return error.PmSchema; defer stm.fini(); var seen: std.StringHashMapUnmanaged(void) = .empty; var outp: std.ArrayList(Post) = .empty; while (try stm.step()) { const priv = try allo.dupe(u8, stm.colText(0)); if ((try seen.getOrPut(allo, priv)).found_existing) continue; try outp.append(allo, .{ .priv = priv, .bund = try allo.dupe(u8, stm.colText(1)) }); } return outp.items; }
pub const Chat = struct { bund: sq.Db, zalo: sq.Db,
pub fn open(iozz: std.Io, pbdb: [:0]const u8, zadb: [:0]const u8) !Chat { var bund = try dbRo(iozz, pbdb, error.NoBund, error.BundSchema); errdefer bund.close(); return .{ .bund = bund, .zalo = try dbRo(iozz, zadb, error.NoZalo, error.ZaloSchema) }; }
pub fn close(self: *Chat) void { self.bund.close(); self.zalo.close(); }
// the non-empty texts of one bundle, in the order sent
pub fn texts(self: *Chat, allo: std.mem.Allocator, iden: []const u8) ![]const []const u8 { var memb = self.bund.prep(SQ.memb) catch return error.BundSchema; defer memb.fini(); var one = self.zalo.prep(SQ.text) catch return error.ZaloSchema; defer one.fini(); try memb.bindText(1, iden); var outp: std.ArrayList([]const u8) = .empty; while (try memb.step()) { try one.bindText(1, memb.colText(0)); try one.bindText(2, memb.colText(1)); try one.bindText(3, memb.colText(2)); if (try one.step()) { const text = try allo.dupe(u8, std.mem.trim(u8, one.colText(0), " \r\n\t")); if (text.len > 0) try outp.append(allo, text); } one.reset(); } return outp.items; } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
