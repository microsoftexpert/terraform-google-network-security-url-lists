# SCOPE.md — terraform-google-network-security-url-lists

## Design intent

Provisions a single `google_network_security_url_lists` — a named, reusable, independently
manageable list of hosts, host patterns, URLs, and URL patterns — intended for Secure Web Proxy
Gateway Security Policy rules to match a caller's destination URL against. Callers manage one
reusable named list instead of inlining the same patterns across every consuming policy.

The resource name's plural `url_lists` (note the trailing `s`) reflects the plural `values` field
this resource manages, not multiple UrlList objects per resource instance — confirmed directly
against the live provider doc's own description ("UrlList proto helps users to set reusable,
independently manageable lists of hosts, host patterns, URLs, URL patterns"), not a naming/RAG
artifact. A future maintainer should not "fix" this module's name to singular for consistency with
the rest of the catalog.

This is a **standalone** module per this module suite's standalone-module convention: a single
keystone resource, no natural `for_each`-managed child collection. It is
**project + location(region)-scoped**, NOT
organization-scoped like this batch's other two modules
(`terraform-google-network-security-security-profile` / `-security-profile-group`) — there is no
`parent` argument on this resource at all, only the standard optional `project` override. GCP does
not have a formal "regional" resource-hierarchy scope the way it has organization/project; what is
actually true here is "project + location(region)-scoped," confirmed by the resource's own computed
`id` format: `projects/{{project}}/locations/{{location}}/urlLists/{{name}}`.

## In scope

- `google_network_security_url_lists.this` — single keystone resource, standalone (no child
  collection).

## Out of scope / consumed by id

- The Secure Web Proxy Gateway Security Policy rule that would reference this URL list by id
  (`google_network_security_gateway_security_policy` / `_rule`, matching an `application_matcher`
  against `values`) — **no module in this catalog manages that resource as of this batch.** This is
  a fully out-of-catalog forward reference, not a wired sibling relationship. See README "Where
  this fits" and `CATALOG_COVERAGE.md`'s Tier 2/Tier 5 notes, which deliberately defer most of the
  `network_security` family's remaining Cloud NGFW/Secure Web Proxy resources (firewall
  endpoints/associations, mirroring/interception deployments, gateway security policies, security
  profiles, URL lists) as a narrower fit than this catalog's basic address-group/TLS-policy
  primitives — this module (along with its two batch-siblings) is the first slice of that deferred
  set to actually be authored.
- The IAM binding granting access to manage or reference this URL list —
  `terraform-google-project-iam-bindings` / a dedicated `google_network_security_url_lists_iam_member`
  usage, not created here (this catalog's additive-IAM-only rule).

**No sibling relationship within this batch.** This module does not consume from or feed into
`terraform-google-network-security-security-profile` or `terraform-google-network-security-security-profile-group`
— those are Cloud NGFW (traffic interception/inspection profile) resources, structurally unrelated
to this Secure Web Proxy (URL-matching) resource, that happen to share the `network_security_*`
Terraform namespace. Stated honestly here rather than fabricating a composition between them.

## Consumes

| Input | Type | Source module |
|---|---|---|
| _(none — this is a foundational security module; every input is caller-supplied literal configuration, not a cross-module reference)_ | | |

## 🔑 Required IAM Roles

- **`roles/networksecurity.admin`** on the target project — grants create/update/delete on URL
  lists, among other `networksecurity.*` permissions.

  **Confirmation status — explicit, not a compliance-ready fact.** No narrower predefined role
  (e.g. a hypothetical `roles/networksecurity.urlListAdmin`) could be independently confirmed for
  this resource in any source available this session — the Terraform resource doc does not cite a
  predefined IAM role by name. This library's established fallback for the entire
  `network_security_*` family (used identically by
  `terraform-google-network-security-address-group`/`-security-profile`/`-security-profile-group`) is
  `roles/networksecurity.admin`. Re-verify against a current predefined-roles reference before
  citing this role name in a compliance artifact.

## ☁️ GCP Prerequisites

- `networksecurity.googleapis.com` API enabled on the target project (via
  `terraform-google-project-services`, applied before this module) — confirmed correct, matching every
  other module in the `network_security_*` family.
- **The real consumer of a UrlList is not modeled anywhere in this catalog as of this batch.** A
  Secure Web Proxy Gateway Security Policy rule (`google_network_security_gateway_security_policy`
  / `_rule`) would be the resource that actually matches inbound/outbound traffic against this
  module's `values` — this is a genuine, documented gap, not an oversight (see Out of scope above).
- No org-policy constraint specific to URL Lists is documented beyond the standard
  `constraints/gcp.resourceLocations` concern that applies to any location-scoped resource — confirm
  the intended `location` is permitted if that constraint is set at the org/folder level.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | `projects/{{project}}/locations/{{location}}/urlLists/{{name}}` (confirmed against the live schema) | No module in this catalog today — a documented forward reference to a Secure Web Proxy Gateway Security Policy rule this library does not yet model |
| `name` | The URL list's name, as supplied | Diagnostic/reference use — no distinct self_link exists on this resource |

**No `self_link`** — confirmed absent from the live schema. Note this batch's OTHER sibling,
`google_network_security_security_profile`, DOES have `self_link` — do not assume family-wide
symmetry.

**No `labels`/`terraform_labels`/`effective_labels`** — this resource's schema has no labels field
of any kind, unlike every other module in this batch/family. A genuine, confirmed omission, not an
oversight — see Provider gotchas.

## Provider gotchas

- **Project + location-scoped, NOT organization-scoped.** Unlike
  `terraform-google-network-security-address-group` (which exposes `parent` for org-or-project scoping),
  this resource has no `parent` argument at all — only the standard optional `project` override,
  left unset per this suite's authentication-model convention. Confirmed by the resource's own `id` format:
  `projects/{{project}}/locations/{{location}}/urlLists/{{name}}`.
- **`location` is genuinely required, with no default** — a real, confirmed distinction from this
  batch's other two modules (`security-profile`/`security-profile-group`), whose `location`
  defaults to `"global"`. The live doc states plainly "(Required) The location of the url lists."
  with no default mentioned; the live Example Usage blocks use a real region value
  (`"us-central1"`), consistent with this being a location(region)-scoped resource. Do not assume
  all three batch-siblings share one location-default pattern.
- **`name`'s format is fully specified in prose** (1-63 characters, letters/numbers/hyphens/
  underscores only, must not start with a digit) — modeled here as a `validation {}` regex
  (`^[A-Za-z_-][A-Za-z0-9_-]{0,62}$`), unlike `terraform-google-network-security-address-group`'s
  undocumented `capacity` ceiling.
- **`values` has no confirmable closed format.** The live doc states only "FQDNs and URLs" with no
  formal grammar; the doc's own "advanced" Example Usage block includes a glob-style path entry
  (`"github.com/example-org/*"`) alongside plain domains. The real matching grammar lives on the
  Secure Web Proxy product documentation, not this resource's Terraform schema, and could not be
  confirmed from any source available this session. This module validates only that each entry is
  a non-empty string — mirroring `terraform-google-network-security-address-group`'s `capacity` reasoning
  (no invented ceiling/format presented as confirmed).
- **No `labels` field at all** — confirmed directly against both the Argument Reference and the
  Attributes Reference. A genuine asymmetry against this batch's other two modules (both of which
  support labels) and against this suite's universal-tail Rule 6 convention. Per that same
  convention's own instruction, this variable is omitted entirely rather than stubbed in as a no-op.
- **Timeouts default to 30 minutes** for create/update/delete — matching the
  `client_tls_policy`/`server_tls_policy` family, NOT this exact batch's other two siblings
  (`security_profile`/`security_profile_group`, both 20 minutes default). A real, confirmed
  asymmetry within this three-module batch.
- `name` and `location` are both part of this resource's own `id`
  (`projects/{{project}}/locations/{{location}}/urlLists/{{name}}`) — changing either destroys and
  recreates the URL list (this suite's blanket "project/region/zone/name are force-new on nearly
  every GCP resource" convention applies here).
- Import supports three formats
  (`projects/{{project}}/locations/{{location}}/urlLists/{{name}}`,
  `{{project}}/{{location}}/{{name}}`, `{{location}}/{{name}}`) — informational, not directly
  actionable for `variables.tf`.

## Design decisions

- `deletion_policy` defaults to `"PREVENT"` (this suite's design-conventions table has no
  pre-existing url-lists row — added by this module as an extension), NOT the provider's own
  `"DELETE"` default, mirroring
  `terraform-google-network-security-address-group`/`terraform-google-kms-keyring`/
  `terraform-google-certificate-authority`'s identical reasoning: a named URL list is intended to be
  referenced by Secure Web Proxy Gateway Security Policy rules, so an accidental destroy of a
  shared, named list has a real blast radius across every (future) consuming policy.
- No hardcoded `location` allow-list — consistent with this catalog's standing decision
  (`terraform-google-kms-keyring`, `terraform-google-certificate-authority`,
  `terraform-google-network-security-address-group`) — GCP adds locations over time; a hardcoded list
  would go stale.
- No `values` glob/URL format validation beyond non-emptiness — no closed format is confirmable
  from the resource schema; inventing one risks rejecting a legitimate pattern the real Secure Web
  Proxy grammar accepts, or accepting one it rejects at `apply`.
- No `labels` variable — this resource's schema has no labels field at all (see Provider gotchas).
- No `project` variable — left unset per this suite's authentication-model convention, matching
  `terraform-google-client-tls-policy`/`terraform-google-server-tls-policy`'s identical precedent. Unlike
  `terraform-google-network-security-address-group`, there is no `parent` argument on this resource to
  expose as a schema-justified scoping exception.
