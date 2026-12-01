// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Label registry, second half: sites, DNS, SSL, cache, security, rules
// Flo: constant array of key + label list > joined into PACK by ut-loca-pack
// I/O: none (constants) > PACK2 rows (UNVERIFIED until cf-cfla-webs map runs on the real site)
// ===================================================================
const Ent = struct { key: []const u8, labs: []const []const u8 };
pub const PACK2 = [_]Ent{
.{ .key = "site_head", .labs = &.{ "Websites", "Domains", "Add a domain" } }, .{ .key = "site_ovrw", .labs = &.{ "Overview", "Quick Actions", "Nameservers" } }, .{ .key = "nsrv_head", .labs = &.{ "Cloudflare Nameservers", "Nameservers" } },
.{ .key = "dnsz_tabz", .labs = &.{"DNS"} }, .{ .key = "dnsz_head", .labs = &.{ "DNS Records", "Records" } }, .{ .key = "dnss_tabz", .labs = &.{"DNSSEC"} }, .{ .key = "dnss_head", .labs = &.{ "DNSSEC", "Enable DNSSEC" } },
.{ .key = "sslz_tabz", .labs = &.{"SSL/TLS"} }, .{ .key = "sslz_head", .labs = &.{ "SSL/TLS Overview", "Encryption mode" } }, .{ .key = "cert_tabz", .labs = &.{"Edge Certificates"} }, .{ .key = "cert_head", .labs = &.{ "Edge Certificates", "Certificates" } },
.{ .key = "sslz_conf", .labs = &.{"Configure"} }, .{ .key = "sslz_save", .labs = &.{"Save"} }, .{ .key = "sslz_done", .labs = &.{ "Encryption mode updated", "Saved" } },
.{ .key = "htps_togl", .labs = &.{"Always Use HTTPS"} }, .{ .key = "htps_head", .labs = &.{ "Always Use HTTPS", "Edge Certificates" } },
.{ .key = "cach_tabz", .labs = &.{"Caching"} }, .{ .key = "cach_head", .labs = &.{ "Caching Configuration", "Browser Cache TTL" } },
.{ .key = "purg_butt", .labs = &.{"Purge Everything"} }, .{ .key = "purg_conf", .labs = &.{ "Purge Everything", "Confirm" } }, .{ .key = "purg_done", .labs = &.{ "Cache purged", "Purge successful", "purged" } },
.{ .key = "purg_cust", .labs = &.{"Custom Purge"} }, .{ .key = "purg_urlz", .labs = &.{ "URL", "Enter URLs" } }, .{ .key = "purg_runz", .labs = &.{"Purge"} },
.{ .key = "dvmd_togl", .labs = &.{"Development Mode"} }, .{ .key = "dvmd_head", .labs = &.{ "Development Mode", "Temporarily bypass" } },
.{ .key = "secu_tabz", .labs = &.{"Security"} }, .{ .key = "secu_head", .labs = &.{ "Security", "Custom rules" } }, .{ .key = "evnt_tabz", .labs = &.{ "Events", "Security events" } }, .{ .key = "evnt_head", .labs = &.{ "Security events", "Events" } },
.{ .key = "wafr_newz", .labs = &.{ "Create rule", "Create custom rule" } }, .{ .key = "wafr_dial", .labs = &.{ "Create custom rule", "Rule name" } },
.{ .key = "rule_tabz", .labs = &.{"Rules"} }, .{ .key = "rule_head", .labs = &.{ "Redirect Rules", "Page Rules", "Rules" } },
.{ .key = "anal_tabz", .labs = &.{ "Analytics & Logs", "Analytics" } }, .{ .key = "anal_head", .labs = &.{ "Web Traffic", "Traffic" } },
.{ .key = "site_name", .labs = &.{ "Enter an existing domain", "Domain" } }, .{ .key = "adds_dial", .labs = &.{ "Add a domain", "Enter an existing domain" } }, .{ .key = "site_dele", .labs = &.{ "Remove Site from Cloudflare", "Remove site" } },
.{ .key = "dnsz_newz", .labs = &.{"Add record"} }, .{ .key = "dnsz_name", .labs = &.{ "Name", "Name (required)" } }, .{ .key = "dnsz_dial", .labs = &.{ "Add record", "Edit record", "Content" } }, .{ .key = "dnsz_edit", .labs = &.{"Edit"} }, .{ .key = "dnsz_dele", .labs = &.{ "Delete", "Delete record" } },
.{ .key = "pric_head", .labs = &.{ "Plans", "Pricing" } } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
