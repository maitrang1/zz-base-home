// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Turn one offer row into a Google localPost JSON body
// Flo: pick topic type > add call-to-action, event dates, offer fields only when set > serialize without nulls
// I/O: Offe (caller) > JSON bytes (caller frees); wire names mirror the Google API
// ===================================================================
const std = @import("std"); const offz = @import("ru-offe-load.zig"); const datz = @import("ut-date-calc.zig");
const Dtz = struct { year: u16, month: u8, day: u8 };
const Sche = struct { startDate: Dtz, endDate: Dtz };
const Evnt = struct { title: []const u8, schedule: Sche };
const Ofer = struct { couponCode: ?[]const u8 = null, redeemOnlineUrl: ?[]const u8 = null, termsConditions: ?[]const u8 = null };
const Ctaz = struct { actionType: []const u8, url: ?[]const u8 = null };
const Post = struct { languageCode: []const u8, summary: []const u8, topicType: []const u8, callToAction: ?Ctaz = null, event: ?Evnt = null, offer: ?Ofer = null };
fn dtzOf(dayz: datz.Dayz) Dtz { return .{ .year = dayz.year, .month = dayz.mont, .day = dayz.dayz }; }
fn orNull(text: []const u8) ?[]const u8 { return if (text.len == 0) null else text; }
pub fn bodyBuil(allo: std.mem.Allocator, offe: offz.Offe) ![]u8 { var post: Post = .{ .languageCode = offe.lang, .summary = offe.text, .topicType = offe.kind }; if (!std.mem.eql(u8, offe.acti, "none")) post.callToAction = .{ .actionType = offe.acti, .url = if (std.mem.eql(u8, offe.acti, "CALL")) null else orNull(offe.urlz) };
if (!std.mem.eql(u8, offe.kind, "STANDARD")) { post.event = .{ .title = offe.titl, .schedule = .{ .startDate = dtzOf(try datz.parse(offe.star)), .endDate = dtzOf(try datz.parse(offe.endz)) } }; } if (std.mem.eql(u8, offe.kind, "OFFER")) { const ofer: Ofer = .{ .couponCode = orNull(offe.code), .redeemOnlineUrl = orNull(offe.urlz), .termsConditions = orNull(offe.term) }; post.offer = ofer; } return std.json.Stringify.valueAlloc(allo, post, .{ .emit_null_optional_fields = false }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
