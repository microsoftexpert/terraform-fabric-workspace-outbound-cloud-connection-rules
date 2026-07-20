# SCOPE.md — terraform-fabric-workspace-outbound-cloud-connection-rules

## Design intent / In scope / Out of scope

Standalone module owning a single `fabric_workspace_outbound_cloud_connection_rules.this` instance — the
per-cloud-connection-type outbound allow/deny posture for one workspace. Newly discovered against the live
provider schema this session. No keystone/child relationship exists (`rules` is a single Attributes Set
argument on one resource instance, not a `for_each`-managed collection of separate resources), so this is
modeled standalone, not composite.

**Important deviation from the original discovery pass:** the initial scaffold assumed this
resource's rule list would reference `terraform-fabric-connection`'s connection IDs (hence the module name
"cloud connection rules"). The **confirmed live schema does not support that** — `rules[].connection_type`
is a plain string classifying a *category* of connector (e.g. `"SQL"`, `"LakeHouse"`), not a reference to
any `fabric_connection` resource instance, and there is no `connection_id`-shaped field anywhere in this
resource's schema. The only genuine cross-module reference in this resource is
`rules[].allowed_workspaces[].workspace_id`, which references **other workspaces** (via
`terraform-fabric-workspace`), not connections. This module's family DAG and examples reflect the confirmed
shape, not the original hypothesis.

Out of scope: the workspace itself (`terraform-fabric-workspace`); the workspace's top-level outbound
public-access switch (`terraform-fabric-workspace-network-communication-policy`, which must be set to
`outbound.default_action = "Deny"` for this module's allow-list to have any effect); gateway-routed
outbound rules (`terraform-fabric-workspace-outbound-gateway-rules`, a distinct resource for a distinct
transport).

## Consumes

| Input | Type | Source module |
|---|---|---|
| `workspace_id` | `string` (required, ForceNew) | `terraform-fabric-workspace`'s `id` output |
| `rules[*].allowed_workspaces` | `set(string)` (optional) | `terraform-fabric-workspace`'s `id` output, for each target workspace permitted for Lakehouse/Warehouse/FabricSql/PowerPlatformDataflows outbound access |

## 🔑 Required Fabric / Entra Permissions

- **Fabric: Workspace Admin role** on the target workspace — outbound access protection configuration
  (of which this resource's rules are a part) requires the Admin role per Microsoft Learn.
- **Entra**: calling Service Principal (or Managed Identity) enabled under the tenant's "Service
  principals can use Fabric APIs" setting; this resource's own provider doc line confirms Service
  Principal authentication is supported (no delegated-auth requirement specific to this resource).
- A Fabric tenant administrator must have separately enabled the relevant tenant setting (see
  Prerequisites) — outside this module's or its caller's control.

## Microsoft Fabric Prerequisites

- Tenant setting **"Configure workspace-level outbound network rules"** must be enabled by a Fabric
  tenant administrator (off by default).
- The workspace must reside on a **Fabric (F SKU) capacity** — outbound access protection (of which this
  resource is a part) supports no other capacity type per Microsoft Learn.
- This resource's `default_action` (top-level) only has effect in combination with
  `terraform-fabric-workspace-network-communication-policy`'s `outbound.default_action`; if that sibling
  resource's outbound posture is left at (or set to) `Allow`, this resource's per-connection-type rules
  are largely moot since public outbound access is not restricted in the first place.
- Universal tenant-level SPN/MSI API access switch (this suite's authentication-model convention).
- Deployment pipelines are not supported alongside workspace outbound access protection.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `workspace_id` | The workspace GUID these rules govern — **primary output**; this resource has no independent `id` attribute | Informational / cross-referencing |
| `default_action` | Effective global fallback default_action, read back from state | Informational |
| `rules` | Effective set of per-connection-type rule objects, read back from state | Informational |

## Provider gotchas

- **No `id` attribute** (confirmed via `terraform providers schema -json`, provider v1.12.0) —
  `workspace_id` is the sole key; outputs lead with `workspace_id`, not `id`.
- `default_action` is **required** with no documented provider-native default — modeled as a required
  module variable rather than guessed, per this suite's secure-by-default convention.
- `rules[].connection_type` has **no documented closed enum** — the provider's own docs show only
  illustrative examples (`SQL`, `LakeHouse`), not an exhaustive value list, so this module cannot validate
  it at `terraform validate` time; a misspelled connection_type is a real, undetected risk until `apply`.
- `rules[].allowed_workspaces` is honored only for connection types Microsoft's docs describe as
  supporting workspace-based filtering: Lakehouse, Warehouse, FabricSql, PowerPlatformDataflows. Setting it
  against any other `connection_type` is accepted by `validate` (a plain string field) but silently ignored
  by the Fabric API.
- `rules` and `allowed_endpoints`/`allowed_workspaces` are all Terraform Plugin Framework Attributes Sets
  (unordered) — this module renders `var.rules` (a caller-keyed map, for readability) into the provider's
  unordered Set shape via a `for` expression in `main.tf`; the map key itself is discarded at that
  boundary and is not a provider-recognized field.

## Design decisions

`rules` is modeled as `map(object({...}))` keyed by a caller-chosen logical name (a house-style
readability convention), even though the underlying provider attribute is an unordered Set with no native
key field of its own — this still gives callers stable, named references to individual rules in their own
`.tf`, and avoids the ambiguity of a bare `list(object({...}))` where a caller must track rule identity by
position. `allowed_endpoints`/`allowed_workspaces` are modeled as flat `set(string)` (hostname patterns /
workspace GUIDs respectively) rather than a `map(object({single_field=string}))`, since each is genuinely a
single-scalar-field repeating structure in the provider schema and a map wrapper would add indirection
without benefit.
