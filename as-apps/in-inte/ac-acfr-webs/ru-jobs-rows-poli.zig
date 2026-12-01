// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: origin access, policies, functions, keys, reports, linked services
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek;
pub const ROWS = [_]Job{
.{ .name = "oac-list", .kind = .acct, .risk = .w, .host = .app, .path = "p_oacz", .need = &.{}, .hint = "list the origin access control settings", .steps = &.{ g(), ek("oacz_head") } },
.{ .name = "oac-create", .kind = .acct, .risk = .w, .host = .app, .path = "p_oacz", .need = &.{.title}, .hint = "create an origin access control setting (--title name); it is free and changes nothing until you attach it", .steps = &.{ g(), c("oacz_newz"), ty("oacz_name", .title), cm("oacz_crea"), ek("oacz_done") } },
.{ .name = "oac-drop", .kind = .acct, .risk = .x, .host = .app, .path = "p_oacz", .once = true, .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a control setting (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("oacz_dele"), ek("dele_dial") } },
.{ .name = "cach-list", .kind = .data, .risk = .w, .host = .app, .path = "p_poca", .need = &.{}, .hint = "list the cache policies", .steps = &.{ g(), ek("cach_head") } },
.{ .name = "oreq-list", .kind = .data, .risk = .w, .host = .app, .path = "p_poor", .need = &.{}, .hint = "list the origin request policies", .steps = &.{ g(), ek("oreq_head") } },
.{ .name = "resp-list", .kind = .data, .risk = .w, .host = .app, .path = "p_pore", .need = &.{}, .hint = "list the response headers policies", .steps = &.{ g(), ek("resp_head") } },
.{ .name = "cdpo-list", .kind = .data, .risk = .w, .host = .app, .path = "p_pocd", .need = &.{}, .hint = "list the continuous deployment policies", .steps = &.{ g(), ek("cdpo_head") } },
.{ .name = "func-list", .kind = .data, .risk = .w, .host = .app, .path = "p_func", .need = &.{}, .hint = "list your CloudFront Functions", .steps = &.{ g(), ek("func_head") } },
.{ .name = "func-view", .kind = .data, .risk = .w, .host = .app, .path = "p_func", .need = &.{.title}, .hint = "open one function: stage and ARN (--title function)", .steps = &.{ g(), cl(.title), ek("func_dtal") } },
.{ .name = "kvst-list", .kind = .data, .risk = .w, .host = .app, .path = "p_kvst", .need = &.{}, .hint = "list the key value stores (names only, never values)", .steps = &.{ g(), ek("kvst_head") } },
.{ .name = "pubk-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_pubk", .need = &.{}, .hint = "list the public keys (signed URL keys)", .steps = &.{ g(), ek("pubk_head") } },
.{ .name = "keyg-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_keyg", .need = &.{}, .hint = "list the key groups", .steps = &.{ g(), ek("keyg_head") } },
.{ .name = "vpco-list", .kind = .data, .risk = .w, .host = .app, .path = "p_vpco", .need = &.{}, .hint = "list the VPC origins", .steps = &.{ g(), ek("vpco_head") } },
.{ .name = "mont-view", .kind = .data, .risk = .w, .host = .app, .path = "p_mont", .need = &.{}, .hint = "open the monitoring overview (requests, errors, alarms)", .steps = &.{ g(), ek("mont_head") } },
.{ .name = "repo-cach", .kind = .data, .risk = .w, .host = .app, .path = "p_rcac", .need = &.{}, .hint = "show the cache statistics report (hit ratio, errors)", .steps = &.{ g(), ek("rcac_head") } },
.{ .name = "repo-popu", .kind = .data, .risk = .w, .host = .app, .path = "p_rpop", .need = &.{}, .hint = "show the popular objects report", .steps = &.{ g(), ek("rpop_head") } },
.{ .name = "repo-usag", .kind = .data, .risk = .w, .host = .app, .path = "p_rusa", .need = &.{}, .hint = "show the usage report (requests, data out)", .steps = &.{ g(), ek("rusa_head") } },
.{ .name = "repo-view", .kind = .data, .risk = .w, .host = .app, .path = "p_rvie", .need = &.{}, .hint = "show the viewers report (devices, browsers, locations)", .steps = &.{ g(), ek("rvie_head") } },
.{ .name = "cert-list", .kind = .data, .risk = .w, .host = .app, .path = "p_cert", .need = &.{}, .hint = "list the ACM certificates (CloudFront reads them from us-east-1)", .steps = &.{ g(), ek("cert_head") } },
.{ .name = "waf-list", .kind = .data, .risk = .w, .host = .app, .path = "p_wafz", .need = &.{}, .hint = "list the web ACLs (firewall rules) for CloudFront", .steps = &.{ g(), ek("wafz_head") } },
.{ .name = "log-list", .kind = .data, .risk = .w, .host = .app, .path = "p_clgp", .need = &.{}, .hint = "list the CloudWatch log groups", .steps = &.{ g(), ek("clgp_head") } },
.{ .name = "metric-view", .kind = .data, .risk = .w, .host = .app, .path = "p_cwmt", .need = &.{}, .hint = "open the CloudWatch metrics (CloudFront namespace)", .steps = &.{ g(), ek("cwmt_head") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
