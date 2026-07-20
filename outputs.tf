# outputs.tf — terraform-google-network-security-url-lists
#
# No `self_link` output: `google_network_security_url_lists` exposes NO `self_link` attribute
# anywhere in its live Attributes Reference (confirmed this session against the live provider
# schema/documentation, cross-checked against the provider's own Attributes Reference chunk of the
# same resource). This is a deliberate,
# documented deviation from the library's default "id then self_link" output ordering — the same
# pattern as `terraform-google-network-security-address-group` and `terraform-google-kms-keyring` — not an
# omission. Note this batch's OTHER sibling, `google_network_security_security_profile`, DOES
# expose `self_link` — do not assume family-wide symmetry.
#
# No `labels`/`terraform_labels`/`effective_labels` outputs either: this resource's schema has no
# labels-related field of any kind (confirmed directly — see variables.tf's file-level comment),
# unlike every other module in this batch/family. `id` and `name` are the only identity outputs
# this resource's schema supports.

output "id" {
 description = "google_network_security_url_lists.this id — projects/{{project}}/locations/{{location}}/urlLists/{{name}} (confirmed against the live schema)."
 value = google_network_security_url_lists.this.id
}

output "name" {
 description = "The URL list's name, as supplied (no distinct self_link is exposed by this resource's schema — see the file-level comment above)."
 value = google_network_security_url_lists.this.name
}
