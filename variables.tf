variable "workspace_id" {
 type = string
 description = <<-EOT
 The GUID of the workspace these outbound cloud connection rules govern. Consume from
 terraform-fabric-workspace's `id` output. `(ForceNew)` on the live schema (v1.12.0, confirmed against
 the live provider documentation) — changing workspace_id replaces this resource
 rather than moving it.
 EOT
}

variable "default_action" {
 type = string
 description = <<-EOT
 Defines the default behavior for all cloud connection types not explicitly listed in `rules`. If
 "Allow", all unspecified connection types are permitted by default. If "Deny", all unspecified
 connection types are blocked unless explicitly allowed by a rule. Acts as the global fallback policy.

 Required by the provider with no documented native default — per this suite's secure-by-default convention, a
 closed enum with no safe implicit default is made a required module variable rather than guessing a
 default that could silently allow broader outbound connectivity than the caller intended. A caller
 building a restrictive posture from scratch should set this to "Deny" explicitly; see examples/basic.
 EOT

 validation {
 condition = contains(["Allow", "Deny"], var.default_action)
 error_message = "default_action must be one of: Allow, Deny."
 }
}

variable "rules" {
 type = map(object({
 connection_type = string
 default_action = string
 allowed_endpoints = optional(set(string), [])
 allowed_workspaces = optional(set(string), [])
 }))
 default = {}
 description = <<-EOT
 Optional map of outbound cloud connection rules, keyed by a caller-chosen logical name (e.g.
 "sql-locked-down", "lakehouse-cross-workspace") — a house-style convention only. The live schema
 models `rules` as an unordered Attributes Set with no native key field of its own (confirmed via
 `terraform providers schema -json`, provider v1.12.0); this module's map key exists purely for
 caller/diff readability and is discarded when rendering the resource's `rules` set in main.tf.

 Each entry:
 connection_type = string # REQUIRED — e.g. "SQL", "LakeHouse", "MySQL", "Web",
 # "Warehouse", "FabricSql", "PowerPlatformDataflows". The
 # provider does NOT document a closed enum for this field
 # (only illustrative examples), so it is typed as a plain
 # string, not validated against a fixed value list — a
 # fabricated/misspelled connection_type is a real risk this
 # module cannot catch at `validate` time; confirm the exact
 # spelling against current Microsoft Fabric documentation
 # before applying.
 default_action = string # REQUIRED — "Allow" | "Deny" — fallback behavior for this
 # specific connection_type, refined further by
 # allowed_endpoints / allowed_workspaces below.
 allowed_endpoints = set(string) # OPTIONAL, default [] — wildcard hostname patterns (e.g.
 # "*.microsoft.com"), honored only for endpoint-filtering-
 # capable connection types (e.g. SQL, MySQL, Web).
 allowed_workspaces = set(string) # OPTIONAL, default [] — workspace GUIDs permitted for
 # outbound access, honored only for connection types that
 # support workspace-based filtering: Lakehouse, Warehouse,
 # FabricSql, PowerPlatformDataflows (per provider docs).
 # Source from a sibling terraform-fabric-workspace's `id`
 # output.

 Leave empty ({}) to rely solely on the top-level default_action for every connection type — the
 starting posture in examples/basic.
 EOT

 validation {
 condition = alltrue([
 for r in values(var.rules): contains(["Allow", "Deny"], r.default_action)
 ])
 error_message = "Each rules entry's default_action must be one of: Allow, Deny."
 }
}

variable "timeouts" {
 type = object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 })
 default = null
 description = <<-EOT
 Optional per-operation timeout overrides, passed through to
 fabric_workspace_outbound_cloud_connection_rules's `timeouts` block. Each value is a duration string
 (e.g. "30m", "1h"). Omit any operation to use the provider's default.
 EOT
}
