// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests: read pd-prod-data's list and car JSON for cars
// Flo: JSON text > listRead / carRead > rows, miss, media, price, dir or CarsJson
// I/O: in-memory text only
// Run: zig build test -Dfile=ru-cars-pars-test.zig
// ===================================================================
const std = @import("std"); const tt = std.testing; const eq = tt.expectEqual; const eqs = tt.expectEqualStrings; const pars = @import("ru-cars-pars.zig");
const LIST = "{\"ok\":true,\"cmd\":\"list\",\"exit\":0,\"sale\":187,\"rows\":[{\"code\":\"cars_RVMG_V3PP\",\"rank\":1,\"name\":\"ford ranger 2017\",\"pric\":380000000,\"titl\":\"Ford Ranger 2017\",\"verdict\":\"ready\"},{\"code\":\"cars_Z4EQ_KC5R\",\"rank\":2,\"name\":\"x\",\"pric\":550000000,\"titl\":\"Xpander\"}]}";
test "the car list: rows, order, sale count, noise before the JSON" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const lst = try pars.listRead(aa, LIST); try eq(@as(i64, 187), lst.sale); try eq(@as(usize, 2), lst.rows.len); try eqs("cars_RVMG_V3PP", lst.rows[0].code); try eq(@as(i64, 380000000), lst.rows[0].pric); try eqs("Xpander", lst.rows[1].titl); const noisy = try pars.listRead(aa, "log line\n" ++ LIST ++ "\n"); try eq(@as(usize, 2), noisy.rows.len); }
test "the list refuses junk, a failed answer and a wrong shape" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectError(error.CarsJson, pars.listRead(aa, "")); try tt.expectError(error.CarsJson, pars.listRead(aa, "not json")); try tt.expectError(error.CarsJson, pars.listRead(aa, "{\"ok\":false,\"rows\":[]}")); try tt.expectError(error.CarsJson, pars.listRead(aa, "{\"ok\":true,\"rows\":[{\"rank\":1}]}")); }
test "one car: blanks, photo count, price and the saved folder" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const bad = try pars.carRead(aa, "{\"ok\":false,\"cmd\":\"car\",\"exit\":3,\"dry_run\":true,\"miss\":[\"FUEL_TYPE\",\"photos\"],\"media\":0,\"form\":\"x\"}"); try eq(@as(usize, 2), bad.miss.len); try eqs("FUEL_TYPE", bad.miss[0]); try eq(@as(i64, 0), bad.media); try eq(false, bad.saved);
const good = try pars.carRead(aa, "{\"code\":\"c\",\"price\":385000000,\"saved\":true,\"dir\":\"D:\\\\x\",\"miss\":[],\"media\":6}"); try eq(@as(usize, 0), good.miss.len); try eq(@as(i64, 6), good.media); try eq(@as(i64, 385000000), good.price); try eq(true, good.saved); try eqs("D:\\x", good.dir); try tt.expectError(error.CarsJson, pars.carRead(aa, "{\"miss\":5}")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
