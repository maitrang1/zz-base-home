// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Label registry, second half: distributions, plan, origin access, policies, reports
// Flo: constant array of key + label list > joined into PACK by ut-loca-pack
// I/O: none (constants) > PACK2 rows (UNVERIFIED until ac-acfr-webs map runs on the real site)
// ===================================================================
const Ent = struct { key: []const u8, labs: []const []const u8 };
pub const PACK2 = [_]Ent{
.{ .key = "dist_head", .labs = &.{ "Distributions", "Distribution" } }, .{ .key = "dist_dtal", .labs = &.{ "Distribution domain name", "Distribution details" } }, .{ .key = "dist_newz", .labs = &.{"Create distribution"} }, .{ .key = "dist_name", .labs = &.{"Distribution name"} }, .{ .key = "dist_wzrd", .labs = &.{ "Get started", "Distribution type" } },
.{ .key = "dist_enab", .labs = &.{"Enable"} }, .{ .key = "dist_enad", .labs = &.{ "Distribution enabled", "enabled successfully" } }, .{ .key = "dist_disa", .labs = &.{"Disable"} }, .{ .key = "dist_disd", .labs = &.{ "Distribution disabled", "Disabled successfully" } }, .{ .key = "dist_dele", .labs = &.{"Delete distribution"} },
.{ .key = "dist_orgn", .labs = &.{"Origins"} }, .{ .key = "orgn_head", .labs = &.{ "Origin name", "Origin domain" } }, .{ .key = "dist_behv", .labs = &.{"Behaviors"} }, .{ .key = "behv_head", .labs = &.{ "Path pattern", "Cache policy" } }, .{ .key = "dist_errs", .labs = &.{"Error pages"} }, .{ .key = "erpg_head", .labs = &.{ "HTTP error code", "Custom error responses" } }, .{ .key = "dist_logs", .labs = &.{"Logging"} }, .{ .key = "logg_head", .labs = &.{ "Standard logging", "Log delivery" } },
.{ .key = "inva_tabs", .labs = &.{"Invalidations"} }, .{ .key = "inva_head", .labs = &.{ "Invalidation details", "Object paths" } }, .{ .key = "inva_newz", .labs = &.{"Create invalidation"} }, .{ .key = "inva_path", .labs = &.{"Object paths"} }, .{ .key = "inva_send", .labs = &.{"Submit invalidation"} }, .{ .key = "inva_done", .labs = &.{ "Invalidation created", "created successfully" } },
.{ .key = "cfpl_head", .labs = &.{ "Pricing plan", "Flat-rate pricing" } }, .{ .key = "cfpl_chng", .labs = &.{"Change plan"} }, .{ .key = "cfpl_dial", .labs = &.{ "Choose your plan", "Flat-rate plan" } },
.{ .key = "oacz_head", .labs = &.{ "Origin access", "Origin access control" } }, .{ .key = "oacz_newz", .labs = &.{"Create control setting"} }, .{ .key = "oacz_name", .labs = &.{"Name"} }, .{ .key = "oacz_crea", .labs = &.{"Create"} }, .{ .key = "oacz_done", .labs = &.{ "Origin access control created", "Created successfully" } }, .{ .key = "oacz_dele", .labs = &.{"Delete control setting"} },
.{ .key = "cach_head", .labs = &.{ "Cache policies", "Managed policies" } }, .{ .key = "oreq_head", .labs = &.{ "Origin request policies", "Origin request" } }, .{ .key = "resp_head", .labs = &.{ "Response headers policies", "Response headers" } }, .{ .key = "cdpo_head", .labs = &.{ "Continuous deployment", "Staging distribution" } },
.{ .key = "func_head", .labs = &.{ "Functions", "CloudFront Functions" } }, .{ .key = "func_dtal", .labs = &.{ "Function details", "Function ARN" } }, .{ .key = "kvst_head", .labs = &.{ "KeyValueStores", "Key value stores" } },
.{ .key = "pubk_head", .labs = &.{ "Public keys", "Public key" } }, .{ .key = "keyg_head", .labs = &.{ "Key groups", "Key group" } }, .{ .key = "vpco_head", .labs = &.{ "VPC origins", "VPC origin" } },
.{ .key = "mont_head", .labs = &.{ "Monitoring", "Alarms" } }, .{ .key = "rcac_head", .labs = &.{ "Cache statistics", "Cache hit ratio" } }, .{ .key = "rpop_head", .labs = &.{ "Popular objects", "Top objects" } }, .{ .key = "rusa_head", .labs = &.{ "Usage", "Usage reports" } }, .{ .key = "rvie_head", .labs = &.{ "Viewers", "Devices" } },
.{ .key = "cert_head", .labs = &.{ "Certificates", "Certificate Manager" } }, .{ .key = "wafz_head", .labs = &.{ "Web ACLs", "Web ACL" } },
.{ .key = "clgp_head", .labs = &.{ "Log groups", "Log group" } }, .{ .key = "cwmt_head", .labs = &.{ "All metrics", "Metrics" } } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
