# Complete example — global deny fallback, with explicit per-connection-type carve-outs for SQL endpoints
# and cross-workspace Lakehouse access.
#
# > ⚠️ allowed_workspaces is honored only for connection types the provider documents as supporting
# > workspace-based filtering: Lakehouse, Warehouse, FabricSql, PowerPlatformDataflows. Setting it on any
# > other connection_type is accepted at `validate` time (it is a plain string field) but is ignored by
# > the Fabric API — confirm connection_type-specific behavior against current Microsoft Fabric docs
# > before relying on it.

terraform {
 required_version = ">= 1.12.0"
 required_providers {
 fabric = {
 source = "microsoft/fabric"
 version = "~> 1.12.0"
 }
 }
}

module "outbound_cloud_connection_rules" {
 source = "../../"

 workspace_id = "11111111-1111-1111-1111-111111111111" # ws-core-curated-prod
 default_action = "Deny"

 rules = {
 "sql-partner-endpoints" = {
 connection_type = "SQL"
 default_action = "Deny"
 allowed_endpoints = [
 "*.partner-bank.example.com",
 ]
 }
 "lakehouse-cross-workspace" = {
 connection_type = "LakeHouse"
 default_action = "Deny"
 allowed_workspaces = [
 "22222222-2222-2222-2222-222222222222", # ws-core-silver-prod
 ]
 }
 }

 timeouts = {
 create = "30m"
 }
}

output "rules" {
 value = module.outbound_cloud_connection_rules.rules
}
