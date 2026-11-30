// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Label registry and page paths, owner overrides win
// Flo: key > labl_over from config > built-in PACK > empty; path key > path_over > built-in PATHS
// I/O: Conf + key (caller) > label list or path (all UNVERIFIED until cj-cjob-webs map runs on the real site)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pak2 = @import("ut-loca-pak2.zig");
pub const Ent = struct { key: []const u8, labs: []const []const u8 };
pub const Pth = struct { key: []const u8, path: []const u8 };
pub const PACK = [_]Ent{ .{ .key = "popu_dism", .labs = &.{ "Dismiss", "Not now", "Close", "Got it", "No thanks", "Skip", "Later" } },
.{ .key = "regi_star", .labs = &.{ "Get Started", "Sign Up" } }, .{ .key = "regi_next", .labs = &.{ "Create your account", "Terms of Service" } },
.{ .key = "emai_boxz", .labs = &.{ "Email", "Email address" } }, .{ .key = "pass_boxz", .labs = &.{"Password"} }, .{ .key = "logi_butt", .labs = &.{ "Sign In", "Log in", "Login" } }, .{ .key = "cons_home", .labs = &.{ "Cron jobs", "Overview" } }, .{ .key = "user_menu", .labs = &.{ "Account menu", "User menu" } }, .{ .key = "logo_butt", .labs = &.{ "Sign Out", "Log out", "Logout" } }, .{ .key = "logi_page", .labs = &.{ "Sign In", "Welcome back", "Login" } }, .{ .key = "forg_link", .labs = &.{ "Forgot your password?", "Forgot password?" } }, .{ .key = "rese_sent", .labs = &.{ "Reset your password", "Check your email" } },
.{ .key = "dele_dial", .labs = &.{ "cannot be undone", "Are you sure" } },
.{ .key = "keyz_head", .labs = &.{ "API keys", "API Keys" } }, .{ .key = "keyz_newz", .labs = &.{ "Create API key", "Create API Key" } }, .{ .key = "keyz_dial", .labs = &.{ "API key name", "name your key" } }, .{ .key = "keyz_dele", .labs = &.{ "Revoke", "Delete API key" } },
.{ .key = "pref_head", .labs = &.{ "Settings", "Preferences" } }, .{ .key = "pref_tzon", .labs = &.{ "Time zone", "Timezone" } }, .{ .key = "pref_save", .labs = &.{"Save preferences"} }, .{ .key = "pref_done", .labs = &.{ "Preferences saved", "Saved" } },
.{ .key = "acct_head", .labs = &.{ "Account", "Account settings" } }, .{ .key = "acct_dele", .labs = &.{"Delete account"} }, .{ .key = "acct_dial", .labs = &.{ "Delete your account", "type your password" } },
.{ .key = "noti_head", .labs = &.{ "Notifications", "Notification settings" } }, .{ .key = "noti_fail", .labs = &.{ "Notify on failure", "Failure notifications" } }, .{ .key = "noti_save", .labs = &.{"Save settings"} }, .{ .key = "noti_done", .labs = &.{ "Settings saved", "Saved" } },
.{ .key = "mmbr_butt", .labs = &.{ "Become a sustaining member", "Sustaining member" } }, .{ .key = "mmbr_dial", .labs = &.{ "Sustaining membership", "pay by hand" } },
.{ .key = "docs_head", .labs = &.{ "Documentation", "Docs" } }, .{ .key = "dsrc_head", .labs = &.{ "Search results", "results" } }, .{ .key = "apid_head", .labs = &.{ "REST API", "API documentation" } }, .{ .key = "faqz_head", .labs = &.{ "Frequently Asked Questions", "FAQ" } } };
pub const PATHS = [_]Pth{ .{ .key = "p_regi", .path = "/signup" }, .{ .key = "p_logi", .path = "/login" }, .{ .key = "p_home", .path = "/" }, .{ .key = "p_jobs", .path = "/jobs" }, .{ .key = "p_stat", .path = "/statuspages" }, .{ .key = "p_pref", .path = "/settings" }, .{ .key = "p_acct", .path = "/settings/account" }, .{ .key = "p_noti", .path = "/settings/notifications" }, .{ .key = "p_keyz", .path = "/settings/api" }, .{ .key = "p_memb", .path = "/en/members/" }, .{ .key = "p_docs", .path = "/index.html" }, .{ .key = "p_dsrc", .path = "/search.html?q={q}" }, .{ .key = "p_apid", .path = "/rest-api.html" }, .{ .key = "p_faq", .path = "/faq/" } };
fn same(aaa: []const u8, bbb: []const u8) bool { return std.mem.eql(u8, aaa, bbb); }
pub fn lab(conf: cfgz.Conf, key: []const u8) []const []const u8 { if (conf.labl_over.map.get(key)) |ovr| return ovr; for (PACK) |ent| { if (same(ent.key, key)) return ent.labs; } for (pak2.PACK2) |ent| { if (same(ent.key, key)) return ent.labs; } return &.{}; }
pub fn known(key: []const u8) bool { const dflt: cfgz.Conf = .{}; return lab(dflt, key).len > 0; }
pub fn allLabs(aren: std.mem.Allocator, conf: cfgz.Conf) ![]const []const u8 { var out: std.ArrayList([]const u8) = .empty; for (PACK) |ent| { const labs = lab(conf, ent.key); for (labs) |lb| try out.append(aren, lb); } for (pak2.PACK2) |ent| { const labs = lab(conf, ent.key); for (labs) |lb| try out.append(aren, lb); } return out.items; }
pub fn pathOf(conf: cfgz.Conf, key: []const u8) []const u8 { if (conf.path_over.map.get(key)) |ovr| return ovr; for (PATHS) |pth| { if (same(pth.key, key)) return pth.path; } return ""; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
