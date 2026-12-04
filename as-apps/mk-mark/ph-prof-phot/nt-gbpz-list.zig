// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Google adapter: list photos on a location (read-only)
// Flo: token > GET media page by page (pageSize 100, up to list_page_maxz) > keep photos only > name, category, created
// I/O: Vctx + Loca (caller) > Lisz (arena owned, more = list was cut); typed NeedSecr Unauth Denied Throttle Server Timeout BadReply
// ===================================================================
const std = @import("std"); const base = @import("nt-vend-base.zig"); const http = @import("nt-http-clie.zig"); const toke = @import("nt-gbpz-toke.zig"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .size = 100 };
pub const Medi = struct { name: []const u8 = "", cate: []const u8 = "", crea: []const u8 = "" };
const Item = struct { name: []const u8 = "", mediaFormat: []const u8 = "", locationAssociation: struct { category: []const u8 = "" } = .{}, createTime: []const u8 = "" };
const Page = struct { mediaItems: []const Item = &.{}, nextPageToken: []const u8 = "" };
pub const Lisz = struct { items: []Medi, more: bool };
pub fn list(vctx: base.Vctx, loca: cfgz.Loca) !Lisz { const allo = vctx.allo; const auth = try toke.tokeGet(vctx); var outp: std.ArrayList(Medi) = .empty; var tokn: []const u8 = ""; var page: u32 = 0; while (page < vctx.conf.list_page_maxz) : (page += 1) { const tail = if (tokn.len > 0) try std.fmt.allocPrint(allo, "&pageToken={s}", .{try http.urlEnc(allo, tokn)}) else ""; const url = try std.fmt.allocPrint(allo, "{s}/v4/{s}/{s}/media?pageSize={d}{s}", .{ vctx.conf.gbpz_apiz_urlz, loca.acct, loca.loca, CF.size, tail });
const resp = try http.request(vctx.gpaz, vctx.iozz, .GET, url, &.{}, "", "", auth, vctx.conf.time_secs * 1000); defer vctx.gpaz.free(resp.body); try http.classify(resp.code, resp.body); const pagz = std.json.parseFromSliceLeaky(Page, allo, resp.body, .{ .ignore_unknown_fields = true, .allocate = .alloc_always }) catch return error.BadReply; for (pagz.mediaItems) |item| { if (item.mediaFormat.len > 0 and !std.mem.eql(u8, item.mediaFormat, "PHOTO")) continue; try outp.append(allo, .{ .name = item.name, .cate = item.locationAssociation.category, .crea = item.createTime }); } if (pagz.nextPageToken.len == 0) return .{ .items = outp.items, .more = false }; tokn = pagz.nextPageToken; } return .{ .items = outp.items, .more = true }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
