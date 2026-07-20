# Basic example — the most restrictive starting posture: deny every cloud connection type by default,
# with no per-connection-type exceptions.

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

 workspace_id = "00000000-0000-0000-0000-000000000000" # ws-core-bronze-prod
 default_action = "Deny"
}

output "default_action" {
 value = module.outbound_cloud_connection_rules.default_action
}
