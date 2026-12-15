// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes and the what/why/fix text
// Flo: error name > exit code (2 usage or input, 4 blocked, 1 fail) > message
// I/O: anyerror (callers) > u8 exit code, Mesg
// ===================================================================
const std = @import("std");
const CF = .{ .fail = 1, .usag = 2, .bloc = 4 };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoCars, error.NoPart, error.NoList, error.BadList, error.NoGrup, error.BadText, error.BadMedi, error.NoToken, error.NoAuthor, error.BadLink, error.NoPhone, error.NoAdb, error.NoKeyb => CF.usag, error.Locked, error.Claims, error.NoOptIn, error.OaAuth, error.Unsure, error.ScreenLost, error.Stopped => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: za-zalo-post help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json is missing, or has a bad or unknown value", .fixz = "check the file and the --conf path" },
error.NoCars => .{ .what = "cars not set up", .whyz = "this partner has no cars_pool_iden", .fixz = "set cars_pool_iden and cars_pool_fold in part_list" },
error.NoSource => .{ .what = "car data not readable", .whyz = "the pool's pd-prod-data or mb-medi-bund database (with cars_scrb: also the partner's scrb or pp-prod-part sort database) is missing or unknown", .fixz = "run the car chain for the pool first (it ends with pd-prod-data); with cars_scrb also pd-prod-desc scrb --live and pp-prod-part runz --live" },
error.NoPart => .{ .what = "unknown partner", .whyz = "--part is not in part_list", .fixz = "add the partner to part_list, or check the id" },
error.NoList => .{ .what = "no group list", .whyz = "cf-grou-list.json is missing in the partner folder", .fixz = "create it; status prints the folder" },
error.BadList => .{ .what = "bad group list", .whyz = "not {\"grou_list\":[{\"name\":..,\"tags\":[..]}]}, or an empty, repeated or dash-led name", .fixz = "fix cf-grou-list.json" },
error.NoGrup => .{ .what = "no group matches", .whyz = "the list is empty or no group has that tag", .fixz = "check --tags against cf-grou-list.json" },
error.BadText => .{ .what = "bad post text", .whyz = "empty, not UTF-8, over text_byte_maxz, or starts with --", .fixz = "fix the --text file; --- on its own line splits versions" },
error.BadMedi => .{ .what = "bad media file", .whyz = "missing, unreadable, too big, too many, or a type not in medi_exts", .fixz = "check the --medi paths" },
error.Claims => .{ .what = "post text refused", .whyz = "the claim checker flagged it", .fixz = "run: lw-clai-chec chek --text \"...\" then reword" },
error.ChekFail => .{ .what = "claim checker did not run", .whyz = "nothing is sent without it", .fixz = "check chek_exec, or set it to \"\" to switch the check off" },
error.NoOptIn => .{ .what = "no opt-in on record", .whyz = "a stranger may be messaged only after they asked for it", .fixz = "record it: cn-cons-ledg grant --cont <phone> --chan zalo --purp care --src <where> --word \"<what they agreed to>\" --live" },
error.ConsFail => .{ .what = "consent checker did not run", .whyz = "no stranger is messaged without it", .fixz = "check cons_exec, and that its chan_list has zalo" },
error.NoToken => .{ .what = "no OA token file", .whyz = "au-zaoa-tokn.json is missing or incomplete in the partner secrets folder", .fixz = "status prints the path; fill app_id, secret_key, refresh_token" },
error.NoAuthor => .{ .what = "no article author", .whyz = "zaoa_auth is empty for this partner", .fixz = "set zaoa_auth in part_list" },
error.BadLink => .{ .what = "bad image link", .whyz = "an OA article takes public https image links only, at least one (the cover)", .fixz = "pass --medi https://...jpg,https://...jpg" },
error.OaAuth => .{ .what = "Zalo refused the OA token", .whyz = "refresh failed or the token is dead", .fixz = "get a new refresh token in the Zalo developer console" },
error.OaReject => .{ .what = "Zalo refused the article", .whyz = "the API answered with an error code (see the line above)", .fixz = "fix the text or links, or check the OA package" },
error.Unsure => .{ .what = "may or may not be posted", .whyz = "the post went out and no clear answer came back", .fixz = "look at your OA page or diary; only if it is not there, rerun with --again" },
error.NoAdb => .{ .what = "adb did not run", .whyz = "Android platform-tools are not installed, or andr_exec is wrong", .fixz = "install them, then set andr_exec to the full adb path" },
error.NoPhone => .{ .what = "phone not ready", .whyz = "phone_iden is empty, or that phone is not connected and allowed", .fixz = "run: adb devices, put the id in phone_iden, accept the prompt on the phone" },
error.NoKeyb => .{ .what = "no PC keyboard on the phone", .whyz = "ADBKeyBoard is not installed, and Vietnamese text needs it", .fixz = "install ADBKeyBoard on the phone (HOW-TO)" },
error.AndrFail => .{ .what = "a phone command failed", .whyz = "adb answered with an error", .fixz = "check the cable and that the phone is unlocked" },
error.ScreenLost => .{ .what = "phone screen did not match", .whyz = "a step found nothing, or more than one match; nothing further was tapped", .fixz = "run: za-zalo-post prof --part <paID> --probe, then fix diar_steps" },
error.Stopped => .{ .what = "stopped", .whyz = "a stop file is in the partner folder", .fixz = "remove it from the folder to run again" },
error.Locked => .{ .what = "another run is active", .whyz = "run.lock in the partner folder is held by a live process", .fixz = "wait for that run to end" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "run: za-zalo-post status" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
