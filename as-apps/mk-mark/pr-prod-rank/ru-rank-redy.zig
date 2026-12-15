// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Ready flag: can a poster publish this product (price, text, photos, and for cars brand, model, year)
// Flo: read the product values > compare with the niche settings > ready yes or no + what is missing (pure)
// I/O: product values + niche settings > Redy (flag + missing words); the text is only checked, never kept; with redy_disk the photo count is the files still on disk (Prod.disk), else the photos pm lists
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pr = @import("st-pmzz-read.zig");
pub const Redy = struct { redy: bool, miss: []const u8 };
fn blnk(text: []const u8) bool { return std.mem.trim(u8, text, " \t\r\n").len == 0; }
pub fn redyOf(allo: std.mem.Allocator, prod: pr.Prod, nich: cfgz.Nich) !Redy { var miss: std.ArrayList([]const u8) = .empty; if (prod.pric <= 0) try miss.append(allo, "price"); if (blnk(prod.text)) try miss.append(allo, "text"); const dsk = nich.redy_disk and prod.disk >= 0; const phot = if (dsk) prod.disk else prod.medi; if (phot < nich.redy_phot_minz) try miss.append(allo, try std.fmt.allocPrint(allo, "{s}{d}", .{ if (dsk) "local photos " else "photos ", phot }));
if (nich.redy_spec) { if (blnk(prod.bran)) try miss.append(allo, "brand"); if (blnk(prod.modl)) try miss.append(allo, "model"); if (prod.year <= 0) try miss.append(allo, "year"); } return .{ .redy = miss.items.len == 0, .miss = try std.mem.join(allo, ", ", miss.items) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
