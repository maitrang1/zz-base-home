// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Flow test for each product's city from loca-list.json: newest mapped group, no default, map edits apply, bad file stops the run
// Flo: fixture sources + a map file > impo > rows on our DB
// I/O: scratch folder only (te-prod-fixt.zig)
// Run: zig build test -Dfile=ru-impo-loca-test.zig
// ===================================================================
const std = @import("std"); const fx = @import("te-prod-fixt.zig"); const sh = @import("st-prod-show.zig"); const lm = @import("ru-loca-map.zig"); const tt = std.testing; const eq = tt.expectEqual;
fn mapPut(f: *fx.Fx, text: []const u8) !void { try std.Io.Dir.cwd().createDirPath(tt.io, f.dirz.data); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = try std.fmt.allocPrint(f.ar.allocator(), "{s}/loca-list.json", .{f.dirz.data}), .data = text }); }
fn post(f: *fx.Fx, iden: []const u8, clus: []const u8, day: i64, thre: []const u8) !void { try f.clusAdd(iden, clus, day, "mazda", "cx5", 2018, 550_000_000, false); try f.bundAdd(iden, "s1", day, "Mazda CX5 2018", "done"); try f.exec(&f.bund, "UPDATE bund SET thre_iden='{s}' WHERE bund_iden='{s}';", .{ thre, iden }); }
fn cityz(f: *fx.Fx, bund: []const u8) ![]const u8 { return f.text(try std.fmt.allocPrint(f.ar.allocator(), "SELECT p.loca_name FROM prod p JOIN sigh s ON s.prod_priv = p.prod_priv WHERE s.bund_iden='{s}';", .{bund})); }
test "city = the newest post's mapped group; no map or no mapped group = empty, never a default; a map edit applies to old products; no outbox event" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try post(&f, "a1", "a1", 10, "g1"); try post(&f, "a2", "a1", 12, "g2"); try post(&f, "a3", "a1", 14, "g9"); try post(&f, "b1", "b1", 11, "g9");
_ = try f.impo(true); try tt.expectEqualStrings("", try cityz(&f, "a1"));
try mapPut(&f, "\xEF\xBB\xBF{\"g1\":{\"name\":\"One\",\"loca\":\"Hà Nội\"},\"g2\":{\"loca\":\"Long Biên, Hà Nội\"},\"g9\":{\"name\":\"No city\"}}"); f.nowz += fx.DAY; const two = try f.impo(true); try eq(@as(u32, 0), two.evnt); try tt.expectEqualStrings("Long Biên, Hà Nội", try cityz(&f, "a1")); try tt.expectEqualStrings("", try cityz(&f, "b1"));
const priv = try f.text("SELECT prod_priv FROM sigh WHERE bund_iden='a1';"); try tt.expectEqualStrings("Long Biên, Hà Nội", (try sh.showOf(f.ar.allocator(), f.dirz.outz, priv)).loca_name);
try mapPut(&f, "{\"g2\":{\"loca\":\"Thanh Xuân, Hà Nội\"}}"); f.nowz += fx.DAY; _ = try f.impo(true); try tt.expectEqualStrings("Thanh Xuân, Hà Nội", try cityz(&f, "a1"));
try mapPut(&f, "{}"); f.nowz += fx.DAY; _ = try f.impo(true); try tt.expectEqualStrings("", try cityz(&f, "a1")); }
test "a broken map stops the run; unknown keys and a too long city are refused" { const long: [101]u8 = @splat('x'); var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try post(&f, "a1", "a1", 10, "g1"); try mapPut(&f, "{\"g1\":{\"loca\":\"A\"},}"); try tt.expectError(error.BadLoca, f.impo(true)); try tt.expect(!f.has(f.dirz.outz));
try tt.expectError(error.BadLoca, lm.pars(f.ar.allocator(), "{\"g1\":{\"city\":\"A\"}}")); try tt.expectError(error.BadLoca, lm.pars(f.ar.allocator(), "{\"g1\":{\"loca\":\"" ++ long ++ "\"}}")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
