# variables.tf — terraform-google-network-security-url-lists
#
# Standalone module: single keystone `google_network_security_url_lists.this`, no
# `for_each`-managed child collection. Verified against the live `hashicorp/google ~> 7.0` schema
# (v7.39.0, confirmed against the live provider schema/documentation, cross-checked
# against the provider's own Argument Reference / Attributes Reference chunks — both sources
# agree):
#
# name (Required) string — "Short name of the UrlList resource to be created. This
# value should be 1-63 characters long, containing only letters,
# numbers, hyphens, and underscores, and should not start with a
# number."
# values (Required) list(string) — "FQDNs and URLs." No further grammar documented.
# location (Required) string, NO default — genuinely required, unlike this batch's
# other two modules (`terraform-google-network-security-security-profile`
# / `-security-profile-group`), whose `location` defaults to
# "global". This resource's doc text does not carry the copy-paste
# "default value is global" bug documented on
# terraform-google-network-security-address-group's `location` argument —
# the doc simply states "(Required) The location of the url lists."
# with no default mentioned at all. Confirmed genuinely required.
# description (Optional) string, free-text, no character ceiling stated in the live doc.
# project (Optional) string — NOT modeled here. Falls back to the provider's configured
# project. Left unset per this suite's authentication-model convention,
# matching terraform-google-client-tls-policy/terraform-google-server-tls-policy's
# identical precedent (no `parent` argument exists on this resource,
# unlike terraform-google-network-security-address-group — there is no
# schema-justified exception to make here).
# deletion_policy (Optional) string, provider default "DELETE", enum DELETE|ABANDON|PREVENT.
# id (computed) projects/{{project}}/locations/{{location}}/urlLists/{{name}}
# create_time, update_time (computed) — confirmed present.
# NO self_link attribute anywhere in the Attributes Reference — confirmed directly; see
# outputs.tf's file-level comment. Note this batch's OTHER sibling,
# `google_network_security_security_profile`, DOES have self_link — do not assume family-wide
# symmetry.
# Timeouts: create/update/delete all supported, 30 minutes default each — matches the
# client_tls_policy/server_tls_policy family, NOT this exact batch's other two siblings
# (security_profile/security_profile_group, both 20 minutes default). A real, confirmed
# asymmetry within this three-module batch.
#
# ------------------------------------------------------------------------------------------------
# CONFIRMED, MATERIAL OMISSION — NO `labels` VARIABLE IN THIS MODULE:
#
# `google_network_security_url_lists` has NO `labels` argument and NO `terraform_labels`/
# `effective_labels` computed attributes at all. Confirmed directly: neither the Argument Reference
# nor the Attributes Reference lists any labels-related field anywhere for this resource — a
# genuine asymmetry against both of this batch's other two modules (security-profile,
# security-profile-group both support labels) and against this suite's universal-tail Rule 6
# convention. Per that same convention's own instruction ("or the resource genuinely does not
# support one — document why in Architecture Notes if so"), this variable is deliberately OMITTED — do not add a no-op `labels`
# variable here for interface consistency with the rest of the catalog. See README Architecture
# Notes / universal-tail checklist item for the README-facing restatement of this same fact.
# ------------------------------------------------------------------------------------------------
# `values` HAS NO CONFIRMABLE CLOSED FORMAT:
#
# The live doc states only "FQDNs and URLs" with no formal grammar, and the doc's own "advanced"
# Example Usage block includes a glob-style path entry (`"github.com/example-org/*"`) alongside
# plain domains. The real matching grammar is documented on the linked Secure Web Proxy product
# page (cloud.google.com/secure-web-proxy/docs/use-url-list), not the Terraform resource doc, and
# could not be confirmed from any source available this session. Mirroring
# terraform-google-network-security-address-group's `capacity` reasoning (no guessed ceiling/format
# hardcoded without confirmation), this module validates only that each entry in `values` is a
# non-empty string — it does NOT invent a URL/glob regex from guesswork.
# ------------------------------------------------------------------------------------------------
# NO `project` VARIABLE:
#
# Unlike terraform-google-network-security-address-group (which exposes `parent` as a schema-justified
# org/project scoping exception), this resource has no `parent` argument at all — only the
# standard optional `project` override, which per this suite's authentication-model convention is left
# unset. This matches terraform-google-client-tls-policy/terraform-google-server-tls-policy's identical
# precedent within this provider. Do not add a `project` variable to "fix" cross-project targeting
# — the caller's root module configures the `google` provider against the intended project.
# ------------------------------------------------------------------------------------------------

variable "name" {
 description = <<-EOT
 Short name of the UrlList resource to be created (`google_network_security_url_lists.this.name`).
 Required, no default. Confirmed live constraint: 1-63 characters long, containing only
 letters, numbers, hyphens, and underscores, and must not start with a number (e.g. `"urlList"`).

 **Force-new and part of this resource's own identity**: `name` is the final path segment of
 the resource's `id`
 (`projects/{{project}}/locations/{{location}}/urlLists/{{name}}`). There is no in-place
 rename; changing this value destroys and recreates the URL list, including any Secure Web
 Proxy Gateway Security Policy rule that would reference its id (no such consuming module
 exists in this catalog yet — see README "Where this fits").
 EOT
 type = string

 validation {
 condition = can(regex("^[A-Za-z_-][A-Za-z0-9_-]{0,62}$", var.name))
 error_message = "name: must be 1-63 characters long, containing only letters, numbers, hyphens, and underscores, and must not start with a number."
 }
}

variable "location" {
 description = <<-EOT
 Google Cloud location for the URL list (`google_network_security_url_lists.this.location`).
 **Required, with deliberately NO default.**

 Confirmed genuinely required — the live doc states plainly "(Required) The location of the
 url lists." with no default mentioned anywhere in the Argument Reference, and the schema-JSON
 fallback records no default in the wire schema either. This is a real, confirmed distinction
 from this batch's other two modules
 (`terraform-google-network-security-security-profile`/`-security-profile-group`), both of whose
 `location` argument defaults to `"global"` — do not assume all three batch-siblings share one
 location-default pattern just because they were scaffolded together. The live doc's own
 Example Usage blocks use a real region value (`"us-central1"`), consistent with this being a
 project + location(region)-scoped resource, never organization-scoped.

 Deliberately NOT validated against a hardcoded location allow-list, consistent with this
 catalog's standing design decision (`terraform-google-kms-keyring`, `terraform-google-certificate-authority`,
 `terraform-google-network-security-address-group`) — GCP adds locations over time and a hardcoded
 list would go stale. An invalid or unavailable location string is rejected by the API at
 `apply`, not caught by this library's plan-only `validate`/`fmt` gate.

 **Force-new**: changing `location` destroys and recreates the URL list (it is part of the
 resource's own `id`).
 EOT
 type = string

 validation {
 condition = length(trimspace(var.location)) > 0
 error_message = "location: must be a non-empty string — this is a required argument with no default (unlike this batch's other two modules, whose location defaults to \"global\")."
 }
}

variable "values" {
 description = <<-EOT
 FQDNs and URLs that make up this URL list
 (`google_network_security_url_lists.this.values`). Required, no default. Confirmed live
 constraint text is only "FQDNs and URLs" — no formal grammar is documented on the Terraform
 resource schema. The live doc's own "advanced" Example Usage block includes a glob-style path
 entry (`"github.com/example-org/*"`) alongside plain domains, but the real matching grammar
 lives on the Secure Web Proxy product documentation, not this resource's schema, and could not
 be confirmed from any source available during authoring.

 **This module deliberately validates only that each entry is a non-empty string** — it does
 NOT hardcode a guessed URL/glob regex, mirroring
 `terraform-google-network-security-address-group`'s identical `capacity`-ceiling reasoning (no
 invented ceiling/format presented as confirmed). A malformed entry that satisfies "non-empty
 string" but violates Secure Web Proxy's real matching grammar is rejected by the API at
 `apply`, not caught by this library's plan-only `validate`/`fmt` gate — consult the Secure Web
 Proxy UrlList how-to guide (see README Related Docs) before adding an unfamiliar pattern.

 Not force-new — updating `values` is an in-place operation.
 EOT
 type = list(string)

 validation {
 condition = length(var.values) > 0 && alltrue([for v in var.values: length(trimspace(v)) > 0])
 error_message = "values: must contain at least one entry, and every entry must be a non-empty string. No stricter URL/glob format is enforced — the real Secure Web Proxy matching grammar is not confirmable from the Terraform resource schema."
 }
}

variable "description" {
 description = "Free-text description of the URL list. Optional; defaults to null. No character ceiling documented in the live schema. Not force-new."
 type = string
 default = null
}

variable "deletion_policy" {
 description = <<-EOT
 Whether Terraform is prevented from destroying the URL list. One of `"DELETE"`, `"ABANDON"`,
 or `"PREVENT"`. Confirmed present on `google_network_security_url_lists` in the live schema,
 provider default `"DELETE"`.

 **`deletion_policy` secure-by-default extension** (this suite's design-conventions table has no
 pre-existing url-lists row — added by this module): defaults to `"PREVENT"` here, NOT the provider's own `"DELETE"`
 default, mirroring `terraform-google-network-security-address-group` / `terraform-google-kms-keyring` /
 `terraform-google-certificate-authority`'s identical reasoning. A named URL list is intended to be
 referenced by Secure Web Proxy Gateway Security Policy rules (no consuming module for those
 exists in this catalog yet — see README "Where this fits"), so an accidental destroy of a
 shared, named list has a real blast radius across every future consuming policy. Set
 `"DELETE"` to accept the provider's native destroy semantics, or `"ABANDON"` to remove the URL
 list from Terraform state without calling the delete API.
 EOT
 type = string
 default = "PREVENT"

 validation {
 condition = contains(["DELETE", "ABANDON", "PREVENT"], var.deletion_policy)
 error_message = "deletion_policy: must be one of \"DELETE\", \"ABANDON\", or \"PREVENT\"."
 }
}

variable "timeouts" {
 description = <<-EOT
 Optional create/update/delete timeouts for `google_network_security_url_lists.this`.
 Confirmed against the live schema: this resource supports all three operations, each
 defaulting to 30 minutes — matching the `client_tls_policy`/`server_tls_policy` family's
 30-minute defaults, NOT this exact batch's other two siblings
 (`security_profile`/`security_profile_group`, both 20 minutes default). Do not assume all
 three batch-siblings share one timeout default just because they were scaffolded together.
 EOT
 type = object({
 create = optional(string)
 update = optional(string)
 delete = optional(string)
 })
 default = null
}
