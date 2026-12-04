// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Site facts for the translate commands: language list, FLORES-200 codes, post and output paths
// Flo: read source/docs/langs.json > drop skip_lang > --lang / --limit > FLORES code from so-lang-flor.json (embedded)
// I/O: site folder + Conf + Args > Lang list; paths as text; read only
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const targ = @import("ct-ctrl-args.zig");
const FLOR = @embedFile("so-lang-flor.json");
pub const Lang = struct { code: []const u8, flor: ?[]const u8 };
pub fn nameOk(name: []const u8) bool { if (name.len == 0 or name.len > 120) return false; for (name) |chr| { if (!(std.ascii.isAlphanumeric(chr) or chr == '-' or chr == '_')) return false; } return true; }
pub fn florOf(allo: std.mem.Allocator, code: []const u8) !?[]const u8 { const valu = try std.json.parseFromSliceLeaky(std.json.Value, allo, FLOR, .{}); const got = valu.object.get(code) orelse return null; return got.string; }
pub fn postPath(allo: std.mem.Allocator, site: []const u8, slug: []const u8) ![]const u8 { return std.fmt.allocPrint(allo, "{s}/source/blogs/{s}.md", .{ site, slug }); }
pub fn outBase(allo: std.mem.Allocator, site: []const u8) ![]const u8 { return std.fmt.allocPrint(allo, "{s}/source/blogs-i18n", .{site}); }
pub fn outPath(allo: std.mem.Allocator, site: []const u8, lang: []const u8, slug: []const u8) ![]const u8 { return std.fmt.allocPrint(allo, "{s}/source/blogs-i18n/{s}/{s}.md", .{ site, lang, slug }); }
pub fn langsOf(allo: std.mem.Allocator, iozz: std.Io, site: []const u8, conf: cfgz.Conf, args: targ.Args) ![]Lang { const path = try std.fmt.allocPrint(allo, "{s}/source/docs/langs.json", .{site}); const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(1 << 20)) catch return error.NoLangs; const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, byte, .{}) catch return error.NoLangs; if (valu != .array) return error.NoLangs; var outp: std.ArrayList(Lang) = .empty; for (valu.array.items) |row| { if (row != .object) return error.NoLangs; const cod = row.object.get("code") orelse return error.NoLangs; if (cod != .string or !nameOk(cod.string)) return error.NoLangs; if (cfgz.inLis(conf.skip_lang, cod.string)) continue; if (args.lang.len > 0 and !std.mem.eql(u8, args.lang, cod.string)) continue; try outp.append(allo, .{ .code = cod.string, .flor = try florOf(allo, cod.string) }); if (args.limt > 0 and outp.items.len >= args.limt) break; } if (outp.items.len == 0) return error.NoLangs; return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
