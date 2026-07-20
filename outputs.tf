output "workspace_id" {
 value = fabric_workspace_outbound_cloud_connection_rules.this.workspace_id
 description = <<-EOT
 The Workspace GUID these outbound cloud connection rules govern. Primary output — this resource has
 no independent `id` attribute on the live schema (confirmed via `terraform providers schema -json`,
 provider v1.12.0); `workspace_id` is the resource's sole identifying key (it is also `(ForceNew)`, so
 changing it replaces the resource rather than moving it).
 EOT
}

output "default_action" {
 value = fabric_workspace_outbound_cloud_connection_rules.this.default_action
 description = "The effective global fallback default_action (Allow | Deny), as read back from the resource."
}

output "rules" {
 value = fabric_workspace_outbound_cloud_connection_rules.this.rules
 description = "The effective set of per-connection-type rules, as read back from the resource (order is not meaningful — the provider models this as an unordered Set)."
}
