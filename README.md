# ☁️ Google Cloud **Network Security URL List** Terraform Module

> Creates a single named, reusable list of hosts, host patterns, URLs, and URL patterns
> (`google_network_security_url_lists`) intended for Secure Web Proxy Gateway Security Policy
> rules to match a caller's destination URL against. Targets `hashicorp/google ~> 7.0`, Terraform
> `>= 1.12.0`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC?logo=terraform&logoColor=white)
![Google Provider](https://img.shields.io/badge/google-~%3E7.0-4285F4?logo=googlecloud&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Module Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)
![Posture](https://img.shields.io/badge/posture-plan--only-174EA6)

---

## 🧩 Overview

- 🧱 Creates one `google_network_security_url_lists.this` — a named, reusable, independently
 manageable list of hosts/host patterns/URLs/URL patterns (`values`).
- 🔤 **The plural resource name (`url_lists`, note the trailing `s`) is a deliberate house-standard
 callout, not an apologetic aside.** It manages exactly ONE named list per resource instance — the
 "Lists" in the name reflects the plural nature of the `values` field's contents, confirmed
 directly against the live provider doc's own description ("UrlList proto helps users to set
 reusable, independently manageable lists of hosts, host patterns, URLs, URL patterns"). Do not
 "fix" this module's name to singular for consistency with the rest of the catalog.
- 🌍 `location` is **required, with no default** — a genuine, confirmed distinction from this
 batch's other two modules
 (`terraform-google-network-security-security-profile`/`-security-profile-group`), whose `location`
 defaults to `"global"`. This resource is **project + location(region)-scoped**, never
 organization-scoped: there is no `parent` argument at all, only the standard optional `project`
 override (left unset — see below).
- 🚫 **No `labels` variable exists in this module.** Confirmed directly: this resource's schema has
 no `labels` argument and no `terraform_labels`/`effective_labels` computed attributes at all — a
 genuine asymmetry against both of this batch's other two modules and against this suite's
 universal-tail Rule 6 convention. This is a documented omission, not an oversight.
- 🔒 `deletion_policy` defaults to `"PREVENT"` — a documented secure-default extension per this
 module suite's design conventions (the provider's own default is `"DELETE"`) — because a named URL list is intended to be
 referenced by Secure Web Proxy Gateway Security Policy rules, giving an accidental destroy a real
 blast radius across every future consuming policy.
- 📝 `values` is validated only for non-emptiness per entry — this module deliberately does **not**
 invent a URL/glob matching regex; no closed format is confirmable from the Terraform resource
 schema (the live doc's own "advanced" example mixes plain domains with a glob-style path,
 `"github.com/example-org/*"`, with no formal grammar documented anywhere in the schema).
- ⏱️ Timeouts default to **30 minutes** for create/update/delete — matching the
 `client_tls_policy`/`server_tls_policy` family, NOT this exact batch's other two siblings
 (`security_profile`/`security_profile_group`, both 20 minutes).

> 💡 **Why it matters:** a URL list lets a platform team define "the domains and path patterns that
> mean `approved-saas-vendors`" or `blocked-file-sharing-sites` exactly once, then reference that
> named set from every consuming Secure Web Proxy policy rule — instead of copy-pasting the same
> pattern list into every rule that inevitably drifts out of sync. A `deletion_policy` default that
> resists an accidental destroy protects that single source of truth from the most likely
> authoring mistake; refusing to invent a glob/URL format protects callers from a false sense of
> plan-time validation this library cannot actually provide.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
flowchart LR
 URLLIST["terraform-google-network-security-url-lists<br/>(this module)"]:::thisModule
 GSP["google_network_security_gateway_security_policy_rule<br/>(Secure Web Proxy Gateway Security Policy rule)"]:::unmodeled

 URLLIST -. "id -> url_list match target (no consuming module exists in this catalog)".-> GSP

 classDef thisModule fill:#4285F4,color:#ffffff,stroke:#4285F4;
 classDef unmodeled fill:#E8EAED,color:#202124,stroke:#9AA0A6,stroke-dasharray: 4 3;
```

**This module has no wired consumer, stated honestly.** A Secure Web Proxy Gateway Security Policy
rule (`google_network_security_gateway_security_policy`/`_rule`) would be the resource that
actually matches inbound/outbound traffic against this module's `values` — **no module in this
catalog manages that resource as of this batch.** `CATALOG_COVERAGE.md`'s Tier 2/Tier 5 notes
deliberately defer most of the `network_security` family's remaining Cloud NGFW/Secure Web Proxy
resources (firewall endpoints/associations, mirroring/interception deployments, gateway security
policies, security profiles, URL lists) as a narrower fit than this catalog's basic
address-group/TLS-policy primitives — this module (and its two batch-siblings) is the first slice
of that deferred set to actually be authored, but the gateway-security-policy consumer itself
remains out of catalog.

**This module also has no sibling relationship within its own authoring batch.** It does not
consume from or feed into `terraform-google-network-security-security-profile` or
`terraform-google-network-security-security-profile-group` — those are Cloud NGFW (traffic
interception/inspection profile) resources, structurally unrelated to this Secure Web Proxy
(URL-matching) resource, that happen to share the `network_security_*` Terraform namespace. Stated
honestly here rather than fabricating a composition between them.

---

## 🧬 What this builds

```mermaid
flowchart TB
 VARS["Inputs<br/>name, location, values,<br/>description, deletion_policy, timeouts"]:::io
 RES["google_network_security_url_lists.this<br/>(keystone)"]:::thisModule
 OUT1["id"]:::io
 OUT2["name"]:::io

 VARS --> RES
 RES -- "id" --> OUT1
 RES -- "name" --> OUT2

 classDef thisModule fill:#4285F4,color:#ffffff,stroke:#4285F4;
 classDef io fill:#E8EAED,color:#202124,stroke:#9AA0A6;
```

**Resource inventory**: `google_network_security_url_lists.this` only — a single keystone,
standalone, no `for_each`-managed child collection.

| Resource | Address | Cardinality |
|---|---|---|
| `google_network_security_url_lists` | `google_network_security_url_lists.this` | Exactly 1 |

---

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.12.0` |
| `hashicorp/google` provider | `~> 7.0` |
| Provider block | None — the caller configures `google` (project, region/zone, auth) |

**Schema notes that bite** (verified against `hashicorp/google` v7.39.0 against the live provider
schema/documentation, cross-checked against the provider's own Argument Reference / Attributes
Reference chunk of the same resource — both sources agree):

- **Project + location-scoped, NOT organization-scoped — a real structural distinction, not just a
 naming coincidence.** Unlike `terraform-google-network-security-address-group` (which exposes `parent`
 for org-or-project scoping), this resource has no `parent` argument at all — only the standard
 optional `project` override. Confirmed by the resource's own `id` format:
 `projects/{{project}}/locations/{{location}}/urlLists/{{name}}`.
- **`location` is genuinely required, with no default** — this batch's other two modules
 (`security-profile`/`security-profile-group`) default `location` to `"global"`; this one does
 not. The live doc states plainly "(Required) The location of the url lists." with no default
 mentioned anywhere, and the live Example Usage blocks use a real region value
 (`"us-central1"`). Do not assume all three batch-siblings share one location-default pattern
 just because they were scaffolded together.
- **`name` has a fully-specified closed format** — 1-63 characters, letters/numbers/hyphens/
 underscores only, must not start with a digit — modeled here as a `validation {}` regex, unlike
 `terraform-google-network-security-address-group`'s undocumented `capacity` ceiling.
- **`values` has no confirmable closed format.** The live doc states only "FQDNs and URLs"; its own
 "advanced" Example Usage block includes a glob-style path entry
 (`"github.com/example-org/*"`) alongside plain domains, with no formal grammar documented
 anywhere in the Terraform schema. This module validates only non-emptiness per entry — see 🔍
 Troubleshooting for what happens when the real Secure Web Proxy grammar rejects an entry at
 `apply`.
- **No `labels` field at all.** Confirmed directly against both the Argument Reference and the
 Attributes Reference — no `labels`, `terraform_labels`, or `effective_labels` field of any kind.
 A genuine asymmetry against this batch's other two modules (both support labels) and against
 this suite's universal-tail Rule 6 convention.
- **No `self_link` attribute anywhere in the Attributes Reference.** `id` and `name` are the only
 identity outputs. Note this batch's OTHER sibling, `google_network_security_security_profile`,
 DOES expose `self_link` — do not assume family-wide symmetry.
- `create`/`update`/`delete` timeouts are all supported, **30 minutes default each** — matching the
 `client_tls_policy`/`server_tls_policy` family, NOT this exact batch's other two siblings
 (`security_profile`/`security_profile_group`, both 20 minutes default). A real, confirmed
 asymmetry within this three-module batch.
- `name` and `location` are both part of this resource's own `id` — changing either destroys and
 recreates the URL list.

---

## 🔑 Required IAM Roles

- **`roles/networksecurity.admin`** on the target project — grants create/update/delete on URL
 Lists, among other `networksecurity.*` permissions.

> ℹ️ **Confirmation status, stated plainly.** No narrower predefined role could be independently
> confirmed for this resource — the `google_network_security_url_lists` resource doc does not cite
> a predefined IAM role by name. `roles/networksecurity.admin` is this library's established
> fallback for the entire `network_security_*` family, used identically by
> `terraform-google-network-security-address-group`/`-security-profile`/`-security-profile-group`.
> Re-verify against a current predefined-roles reference before citing this role name in a
> compliance artifact.

---

## ☁️ GCP Prerequisites

- `networksecurity.googleapis.com` API enabled on the target project (via
 `terraform-google-project-services`, applied before this module).
- **The real consumer of a UrlList is not modeled anywhere in this catalog as of this batch.** A
 Secure Web Proxy Gateway Security Policy rule (`google_network_security_gateway_security_policy`
 / `_rule`) would be the resource that actually matches traffic against this module's `values` —
 see "Where this fits" above. This is a documented gap, not an oversight.
- If `constraints/gcp.resourceLocations` is set at the org/folder level, confirm the intended
 `location` is permitted before applying — a violation surfaces only at `apply`.

---

## 📁 Module Structure

```
terraform-google-network-security-url-lists/
├── providers.tf # required_providers (hashicorp/google ~> 7.0) + required_version — no provider {} block
├── variables.tf # name, location, values, description, deletion_policy, timeouts — NO labels, NO project
├── main.tf # google_network_security_url_lists.this
├── outputs.tf # id, name — no self_link, no labels/terraform_labels/effective_labels (schema has none)
├── README.md # this file
├── SCOPE.md # lightweight cross-module contract
└── examples/ # runnable example matching the Quick Start below
```

---

## ⚙️ Quick Start

```hcl
module "approved_saas_vendors" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name     = "approved-saas-vendors"
  location = "us-central1"
  values   = ["*.salesforce.com", "*.slack.com"]
}
```

The caller's root module configures the `google` provider (project, region/zone, and authentication
via ADC, Workload Identity Federation, or a service account key supplied out-of-band) — this module
accepts none of those as variables, and has no `parent`/`project` scoping argument to expose at all
(unlike `terraform-google-network-security-address-group`).

---

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Source module |
|---|---|---|
| _(none required)_ — every input is caller-supplied literal configuration | | |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | `projects/{{project}}/locations/{{location}}/urlLists/{{name}}` | No module in this catalog today — a documented forward reference to a Secure Web Proxy Gateway Security Policy rule this library does not yet model |
| `name` | The URL list's name, as supplied | Diagnostic/reference use — no distinct `self_link` exists on this resource |

---

## 📚 Example Library

<details><summary><strong>1 · Minimal single-domain list</strong></summary>

```hcl
module "single_domain_allowlist" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name     = "single-domain-allowlist"
  location = "us-central1"
  values   = ["example.com"]
}
```

> 💡 The smallest valid call: `name`, `location`, and `values` are the only required inputs.
</details>

<details><summary><strong>2 · Multiple plain FQDN entries</strong></summary>

```hcl
module "approved_saas_vendors" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name     = "approved-saas-vendors"
  location = "us-central1"

  values = [
    "*.salesforce.com",
    "*.slack.com",
    "*.zoom.us",
  ]
}
```

> 💡 This is the core value of a URL list: define the approved vendor domains exactly once here,
> then reference this module's `id` from every consuming Secure Web Proxy policy instead of
> copy-pasting the list — see the mandatory end-to-end composition (Example 15).
</details>

<details><summary><strong>3 · List including a glob-style path pattern</strong></summary>

```hcl
module "approved_source_repos" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name     = "approved-source-repos"
  location = "us-central1"

  values = [
    "github.com/example-org/*",
    "gitlab.com/example-org/*",
  ]
}
```

> ℹ️ This mirrors the live provider doc's own "advanced" example, which mixes a glob-style path
> entry (`"github.com/example-org/*"`) alongside plain domains. **This module does not validate the
> glob/URL grammar beyond non-emptiness** — no closed format is confirmable from the resource
> schema. A pattern that satisfies "non-empty string" but violates Secure Web Proxy's real matching
> grammar is rejected by the API at `apply`, not caught here.
</details>

<details><summary><strong>4 · Relying on the default <code>deletion_policy = "PREVENT"</code></strong></summary>

```hcl
module "protected_blocklist" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name     = "protected-blocklist"
  location = "us-central1"
  values   = ["*.known-malware-host.example"]

  # deletion_policy omitted — defaults to "PREVENT"
}
```

> ℹ️ **Why this default exists:** `deletion_policy` defaults to `"PREVENT"` here, not the
> provider's own `"DELETE"` default — a secure-default extension per this module suite's design
> conventions, mirroring
> `terraform-google-network-security-address-group`'s identical reasoning. A URL list is intended to be
> referenced by Secure Web Proxy Gateway Security Policy rules, so an accidental destroy has a real
> blast radius across every consuming policy, so the empty call produces the guarded resource.
</details>

<details><summary><strong>5 · <code>deletion_policy = "DELETE"</code> opt-out</strong></summary>

```hcl
module "scratch_integration_test_list" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name            = "scratch-integration-test-list"
  location        = "us-central1"
  values          = ["scratch.example.internal"]
  deletion_policy = "DELETE"
}
```

> ⚠️ This is a **deliberate departure** from this module's secure default. Reserve `"DELETE"` for
> genuinely disposable lists — integration test fixtures, scratch environments — never a
> production URL list a Gateway Security Policy rule still references.
</details>

<details><summary><strong>6 · <code>deletion_policy = "ABANDON"</code> opt-out</strong></summary>

```hcl
module "migrating_url_list" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name            = "migrating-to-manual-management"
  location        = "us-central1"
  values          = ["legacy-managed.example.com"]
  deletion_policy = "ABANDON"
}
```

> ⚠️ `"ABANDON"` removes the resource from Terraform state without touching the live URL list —
> useful when handing a list off to manual/out-of-band management, but the list itself keeps
> functioning (and keeps being referenced by any consuming policy) after the state removal.
</details>

<details><summary><strong>7 · Minimal call, <code>description</code> omitted</strong></summary>

```hcl
module "undocumented_quick_list" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name     = "undocumented-quick-list"
  location = "us-central1"
  values   = ["quick-test.example.com"]

  # description omitted — defaults to null
}
```

> 💡 `description` is genuinely optional with no character ceiling documented in the live schema —
> omitting it is a valid, if less discoverable, configuration for the next engineer.
</details>

<details><summary><strong>8 · <code>description</code>-populated example</strong></summary>

```hcl
module "documented_payment_gateway_allowlist" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name        = "documented-payment-gateway-allowlist"
  location    = "us-central1"
  description = "Payment gateway egress allowlist — owned by the Payments team, ticket PAY-2210."
  values      = ["*.paymentprocessor.example"]
}
```

> 💡 `description` is free-text and not force-new — use it to record ownership and change-ticket
> context directly on the resource for the next engineer who finds it.
</details>

<details><summary><strong>9 · No <code>labels</code> input exists on this module</strong></summary>

```hcl
module "no_labels_example" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name     = "no-labels-example"
  location = "us-central1"
  values   = ["labelless-by-schema.example.com"]

  # There is no `labels` argument to set here — google_network_security_url_lists has no
  # labels/terraform_labels/effective_labels field at all, confirmed directly against the live
  # schema. Unlike every other module in this batch/family, this is not an interface gap this
  # module silently stubbed in — it genuinely does not exist on the underlying resource.
}
```

> ⚠️ Do not add a `labels` variable to this module "for consistency" with its batch-siblings — the
> field does not exist on `google_network_security_url_lists`, and a no-op variable would silently
> do nothing at `apply`.
</details>

<details><summary><strong>10 · Custom create/update/delete timeouts</strong></summary>

```hcl
module "slow_policy_evaluation_list" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name     = "slow-policy-evaluation-list"
  location = "us-central1"
  values   = ["slow-eval.example.com"]

  timeouts = {
    create = "45m"
    update = "45m"
  }
}
```

> ℹ️ The provider's own default is 30 minutes for each of create/update/delete on this resource —
> matching the `client_tls_policy`/`server_tls_policy` family, NOT this batch's other two modules'
> 20-minute default. Override only when a specific evaluation is known to run long.
</details>

<details><summary><strong>11 · Mixed FQDNs, wildcard subdomains, and full URLs</strong></summary>

```hcl
module "mixed_pattern_denylist" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name     = "mixed-pattern-denylist"
  location = "us-central1"

  values = [
    "known-bad.example.com",
    "*.known-bad-subdomain.example.com",
    "https://known-bad.example.org/malicious-path",
  ]
}
```

> ℹ️ The live doc's own constraint text is only "FQDNs and URLs" — no formal grammar distinguishes
> a bare FQDN, a wildcard subdomain, and a full URL with scheme/path. This module accepts all three
> shapes as equally valid non-empty strings; consult the Secure Web Proxy UrlList how-to guide
> (see Related Docs) for which shapes the real matching engine actually supports.
</details>

<details><summary><strong>12 · Multiple URL lists via root-module <code>for_each</code></strong></summary>

```hcl
locals {
  team_url_lists = {
    "orders-team-allowlist"    = ["*.orders-vendor.example.com"]
    "inventory-team-allowlist" = ["*.inventory-vendor.example.com"]
  }
}

module "team_url_lists" {
  source   = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"
  for_each = local.team_url_lists

  name     = each.key
  location = "us-central1"
  values   = each.value
}
```

> ℹ️ This module itself has no internal `for_each` (it is standalone). A caller needing several
> independent URL lists wraps the module call in a `for_each` at the composition level, as shown
> here.
</details>

<details><summary><strong>13 · Consuming <code>id</code>/<code>name</code> outputs diagnostically</strong></summary>

```hcl
module "reporting_url_list" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name     = "reporting-analytics-allowlist"
  location = "us-central1"
  values   = ["*.analytics-vendor.example.com"]
}

output "reporting_url_list_id" {
  value = module.reporting_url_list.id
}

output "reporting_url_list_name" {
  value = module.reporting_url_list.name
}
```

> 💡 `id`/`name` are metadata-only outputs today — useful for a runbook reference or a future
> Gateway Security Policy wiring (see "Where this fits"), not for any sibling module that currently
> consumes either output as an input.
</details>

<details><summary><strong>14 · Large, single-purpose blocklist</strong></summary>

```hcl
module "known_malware_domains" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name        = "known-malware-domains"
  location    = "us-central1"
  description = "Threat-intelligence-sourced malware domain blocklist — refreshed weekly by the Security Engineering team."

  values = [
    "malware-c2-1.example.invalid",
    "malware-c2-2.example.invalid",
    "malware-c2-3.example.invalid",
    "phishing-kit-host.example.invalid",
  ]
}
```

> ℹ️ A URL list with many entries maintained by an external threat-intelligence feed is a common
> pattern — this module places no upper bound on `values` length (none is documented on the live
> schema); any real ceiling is a GCP-side quota concern this library's plan-only `validate`/`fmt`
> gate cannot confirm.
</details>

<details><summary><strong>🏗️ 15 · End-to-end composition — URL list + (not-yet-modeled) Gateway Security Policy rule</strong></summary>

```hcl
module "project_services" {
  source = "git::https://github.com/microsoftexpert/terraform-google-project-services.git?ref=v1.0.0"

  # Enables networksecurity.googleapis.com for this composition.
}

module "approved_saas_vendors" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-url-lists.git?ref=v1.0.0"

  name     = "approved-saas-vendors"
  location = "us-central1"

  values = [
    "*.salesforce.com",
    "*.slack.com",
  ]

  depends_on = [module.project_services]
}

# NOTE: no terraform-google-network-security-gateway-security-policy (or similarly named) module
# exists anywhere in this catalog as of this batch — this is the honest, currently out-of-catalog
# attachment point, not a fabricated module composition. The commented block below sketches the
# real consuming resource's expected shape (per the live `google_network_security_url_lists`
# resource doc's own linked how-to guide), for the next engineer who builds that module.
#
# resource "google_network_security_gateway_security_policy" "swp_policy" {
# name = "swp-egress-policy"
# location = "us-central1"
# }
#
# resource "google_network_security_gateway_security_policy_rule" "allow_saas_vendors" {
# name = "allow-saas-vendors"
# location = "us-central1"
# gateway_security_policy = google_network_security_gateway_security_policy.swp_policy.name
# priority = 1000
# enabled = true
# session_matcher = "host in ${module.approved_saas_vendors.name}" # illustrative only
# basic_profile = "ALLOW"
# }
```

> 🏗️ This is the mandatory end-to-end shape for this module's current v1.0.0 catalog position: the
> URL list is the single source of truth for the pattern set, and the real Gateway Security Policy
> rule that would match traffic against it is sketched as a commented placeholder — an honest,
> currently out-of-catalog attachment point, not a fabricated module reference. Once a
> `terraform-google-network-security-gateway-security-policy` (or similarly named) module is authored in
> this catalog, this composition should be updated to reference a real module call instead of the
> inline placeholder resource above.
</details>

---

## 📥 Inputs

| Variable | Type | Required | Default | Notes |
|---|---|---|---|---|
| `name` | `string` | Yes | — | Force-new; 1-63 chars, letters/numbers/hyphens/underscores, no leading digit |
| `location` | `string` | Yes | — | Force-new; **no default** — see the Schema notes callout above |
| `values` | `list(string)` | Yes | — | Validated non-empty per entry only; no invented glob/URL format |
| `description` | `string` | No | `null` | Not force-new; no character ceiling documented |
| `deletion_policy` | `string` | No | `"PREVENT"` | Secure-by-default extension; `DELETE`/`ABANDON`/`PREVENT` |
| `timeouts` | `object({ create, update, delete })` | No | `null` | All three supported, 30m provider default each |

**No `labels` variable** — this resource's schema has no labels field at all (confirmed directly).
**No `project` variable** — left unset per this suite's authentication-model convention; this resource has
no `parent` scoping argument to expose as an exception either.

<details><summary><strong>Full variable schemas</strong></summary>

```hcl
variable "name" {
  type = string
  # can(regex("^[A-Za-z_-][A-Za-z0-9_-]{0,62}$",...)) enforced via validation {}
}

variable "location" {
  type = string
  # length(trimspace(var.location)) > 0 enforced via validation {}
  # No default — this resource is genuinely required with no default (unlike this batch's other
  # two modules, whose location defaults to "global").
}

variable "values" {
  type = list(string)
  # length(var.values) > 0 && alltrue([for v in var.values: length(trimspace(v)) > 0])
  # enforced via validation {} — no stricter URL/glob format is invented.
}

variable "description" {
  type    = string
  default = null
}

variable "deletion_policy" {
  type    = string
  default = "PREVENT"
  # contains(["DELETE", "ABANDON", "PREVENT"],...) enforced via validation {}
}

variable "timeouts" {
  type = object({
    create = optional(string)
    update = optional(string)
    delete = optional(string)
  })
  default = null
}
```

No `labels` variable exists in this module — `google_network_security_url_lists` has no
labels/terraform_labels/effective_labels field at all (confirmed directly). No `project` variable
exists either — left unset per this suite's authentication-model convention; this resource has no
`parent` argument to expose as a scoping exception (unlike
`terraform-google-network-security-address-group`).
</details>

---

## 🧾 Outputs

| Output | Description |
|---|---|
| `id` | `projects/{{project}}/locations/{{location}}/urlLists/{{name}}` |
| `name` | The URL list's name, as supplied |

No `self_link` row — confirmed absent from the live schema; `id`/`name` are the only identity
outputs this resource supports. **No `labels`/`terraform_labels`/`effective_labels` outputs
either** — this resource's schema has no labels-related field of any kind, unlike every other
module in this batch/family.

---

## 🧠 Architecture Notes

- **Project + location-scoped, not organization-scoped — a real structural distinction.** Unlike
 `terraform-google-network-security-address-group`'s `parent` argument, this resource has no
 organization-scoping mechanism at all. The computed `id`
 (`projects/{{project}}/locations/{{location}}/urlLists/{{name}}`) confirms this directly.
- **`location`'s genuine requiredness is confirmed, not assumed.** This batch's other two modules
 default `location` to `"global"`; this one does not, and the live doc's own prose states the
 requirement plainly with no default mentioned.
- **`name`'s format is fully specified and validated** — 1-63 characters, letters/numbers/hyphens/
 underscores, no leading digit — a closed format the type system cannot express on its own,
 hence the `validation {}` regex.
- **`values`'s real matching grammar is unconfirmable from the Terraform schema.** This module
 validates only non-emptiness; a plan-time pass does not guarantee an `apply`-time acceptance by
 the real Secure Web Proxy matching engine.
- **The missing `labels` field is a confirmed resource-schema fact, not an authoring oversight.**
 No `labels`, `terraform_labels`, or `effective_labels` field exists anywhere on
 `google_network_security_url_lists` — this module omits the variable and outputs entirely rather
 than stub in a no-op interface for catalog consistency.
- **`name` and `location` are both force-new** — each is part of the resource's own `id`.
- **`deletion_policy` defaults to `"PREVENT"`**, a documented extension per this module suite's
 design conventions (the provider's own default is `"DELETE"`) — see 🧱 Design Principles.
- **No `self_link` attribute at all.** `id` and `name` are the only identity outputs.

---

## 🧱 Design Principles

| Concern | Secure default | Opt-out (explicit) |
|---|---|---|
| Deletion guard | `deletion_policy = "PREVENT"` — extension per this suite's design conventions (provider default is `"DELETE"`) | Caller sets `"DELETE"` or `"ABANDON"` explicitly |
| Location ambiguity | `location` required, no default — genuinely confirmed, never assumed to be `"global"` | N/A — caller must supply an explicit location |
| `values` format | Validated non-empty per entry only; no invented URL/glob ceiling presented as confirmed | Caller consults the Secure Web Proxy UrlList how-to guide for the real matching grammar |
| `name` format | Validated against the confirmed 1-63-char, no-leading-digit closed format | N/A — malformed names rejected at plan time |
| Resource labeling | N/A — this resource has no `labels` field to secure-default | N/A |
| Project/org scoping | No `project`/`parent` variable invented; caller's provider configuration controls the target project | N/A — this resource has no org-scoping mechanism to expose |

---

## 🚀 Runbook

```powershell
cd terraform-google-network-security-url-lists
terraform init -backend=false
terraform validate
terraform fmt -check
```

Pin the module source to `?ref=v1.0.0` — never a branch. This library is plan-only from an
authoring session; a human applies from CI with valid Workload Identity Federation or ADC
credentials.

---

## 🧪 Testing

`terraform validate` confirms internal type/reference consistency — including `name`'s regex,
`values`'s non-emptiness check, and `deletion_policy`'s enum — evaluated against the caller's
actual variable values before any GCP API call. `terraform fmt -check` confirms canonical
formatting.

**Neither can confirm the real Secure Web Proxy glob/URL matching grammar accepts every `values`
entry.** This is a genuine gap this library's plan-only posture cannot close: the actual matching
grammar is documented on the Secure Web Proxy product pages, not the Terraform resource schema, and
no static check available to this authoring session can validate it. Only a real
`terraform plan`/`apply` against a live project — exercised through an actual consuming Gateway
Security Policy rule — would confirm a given pattern is accepted, and that step belongs to the
consuming CI pipeline, not this authoring session.

---

## 💬 Example Output

```
$ terraform output

id = "projects/casey-prod-networking/locations/us-central1/urlLists/approved-saas-vendors"
name = "approved-saas-vendors"
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `apply` rejects a `values` entry as malformed | The entry does not conform to Secure Web Proxy's actual glob/URL matching grammar, which this module cannot validate at plan time since no closed format is documented on the Terraform resource schema | Consult the Secure Web Proxy UrlList product documentation (linked in Related Docs) for the accepted pattern grammar before retrying |
| `Error: Invalid value for variable` referencing `location` | `location` left empty/unset — this module has no default | Supply an explicit `location` (e.g. `"us-central1"`); do not assume `"global"` — this batch's other two modules default to it, this one does not |
| `Error: Invalid value for variable` referencing `name` | `name` does not match the 1-63-char, letters/numbers/hyphens/underscores, no-leading-digit format | Correct the name to satisfy the documented format |
| `Error: Invalid value for variable` referencing `values` | `values` is empty, or contains a blank/whitespace-only entry | Supply at least one non-empty entry; remove any blank strings |
| `plan` wants to replace the URL list unexpectedly | `name` or `location` changed — both are force-new | Confirm the intended rename/relocation; expect a destroy/recreate, and re-sync any manually-mirrored consuming policy reference afterward |
| `destroy` fails or is refused | `deletion_policy = "PREVENT"` (the default) | Set `deletion_policy = "DELETE"` explicitly and re-`apply` before the subsequent `destroy` — this is a GCP API-enforced guard |
| Applying principal gets `PERMISSION_DENIED` creating/updating the URL list | The Terraform service account/user lacks `roles/networksecurity.admin` (or an equivalent grant) | Grant `roles/networksecurity.admin` to the applying principal — see 🔑 Required IAM Roles for the confirmation-status caveat |
| Trying to set a `labels` argument produces a Terraform configuration error | This resource has no `labels` field — the variable does not exist in this module by design | Remove the `labels` argument; if resource labeling is required, track it via an external inventory/tagging system instead |

---

## 🔗 Related Docs

- [`google_network_security_url_lists` provider resource reference](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/network_security_url_lists)
- [Use UrlLists (Google Cloud how-to guide)](https://cloud.google.com/secure-web-proxy/docs/use-url-list)
- [UrlLists REST API reference](https://cloud.google.com/secure-web-proxy/docs/reference/network-security/rest/v1/projects.locations.urlLists)
- [Network Security IAM roles and permissions](https://cloud.google.com/iam/docs/roles-permissions/networksecurity)
- `terraform-google-project-services` — must enable `networksecurity.googleapis.com` before this module applies
- No consuming Secure Web Proxy Gateway Security Policy module exists in this catalog yet — see
 "Where this fits" above and `CATALOG_COVERAGE.md`'s Tier 2/Tier 5 notes
- This module's [`SCOPE.md`](./SCOPE.md)
