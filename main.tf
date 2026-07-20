# terraform-fabric-workspace-outbound-cloud-connection-rules — main.tf
#
# Thin, total renderer over fabric_workspace_outbound_cloud_connection_rules. `rules` and `timeouts` are
# Terraform Plugin Framework Attributes (a Set and a nested object, respectively) on the live schema
# (v1.12.0, confirmed against the live provider schema, and cross-checked against
# `terraform providers schema -json`) — not classic HCL nested Blocks — so both are assigned directly
# with `=`, never wrapped in a `dynamic` block. The caller-keyed `var.rules` map is flattened into the
# provider's unordered Set shape via a `for` expression; the map key itself is discarded at this
# boundary (house-style readability aid only, not a provider-recognized field).

resource "fabric_workspace_outbound_cloud_connection_rules" "this" {
 workspace_id = var.workspace_id
 default_action = var.default_action

 rules = [
 for _, rule in var.rules: {
 connection_type = rule.connection_type
 default_action = rule.default_action
 allowed_endpoints = [
 for hostname in try(rule.allowed_endpoints, []): { hostname_pattern = hostname }
 ]
 allowed_workspaces = [
 for ws_id in try(rule.allowed_workspaces, []): { workspace_id = ws_id }
 ]
 }
 ]

 timeouts = var.timeouts == null ? null: {
 create = try(var.timeouts.create, null)
 read = try(var.timeouts.read, null)
 update = try(var.timeouts.update, null)
 delete = try(var.timeouts.delete, null)
 }
}
