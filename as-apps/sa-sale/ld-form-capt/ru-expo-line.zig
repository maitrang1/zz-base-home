// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One lead as a pn-part-dire import line (JSONL)
// Flo: lead row > mail + name + phone > meta (source, chat id, consent flag, tags) > one JSON line
// I/O: Lead row (caller) > JSON text (arena owned), keys per pn-part-dire impo
// ===================================================================
const std = @import("std"); const rows = @import("st-lead-rows.zig");
const CF = .{ .tagz = "lead" };
const Meta = struct { sour_name: []const u8, chat_iden: ?[]const u8 = null, cons_flag: bool = true, tags: []const []const u8 };
const Line = struct { mail: []const u8, full_name: ?[]const u8 = null, phon: ?[]const u8 = null, meta: Meta };
pub fn lineMake(allo: std.mem.Allocator, lead: rows.Lead) ![]const u8 { const sour = try std.fmt.allocPrint(allo, "{s}:{s}", .{ lead.firs_srcz, lead.firs_tagz }); const tags = try allo.dupe([]const u8, &.{ CF.tagz, sour }); const line: Line = .{ .mail = lead.mail, .full_name = if (lead.name.len > 0) lead.name else null, .phon = if (lead.phon.len > 0) lead.phon else null, .meta = .{ .sour_name = sour, .chat_iden = if (lead.cidz.len > 0) lead.cidz else null, .tags = tags } }; return std.json.Stringify.valueAlloc(allo, line, .{ .emit_null_optional_fields = false }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
