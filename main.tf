# main.tf — terraform-google-network-security-url-lists
#
# Standalone module (per this module suite's standalone-module convention): single keystone resource `this`, no natural
# for_each-managed child collection. This module manages ONLY the URL list itself — a named,
# reusable, independently-manageable list of hosts/host patterns/URLs/URL patterns intended for
# Secure Web Proxy Gateway Security Policy rules to match a caller's destination URL against. It
# never creates the Gateway Security Policy rule that would consume this list's id — no such
# module exists anywhere in this catalog yet (see SCOPE.md / README "Where this fits").
#
# Does NOT emit a `project` argument (left unset per this suite's authentication-model convention — this
# resource has no `parent` scoping argument to expose instead, unlike
# terraform-google-network-security-address-group). Does NOT emit a `labels` argument — this resource's
# schema has no labels field at all (confirmed directly; see variables.tf's file-level comment).

resource "google_network_security_url_lists" "this" {
 name = var.name
 location = var.location
 values = var.values

 description = try(var.description, null)

 deletion_policy = var.deletion_policy

 dynamic "timeouts" {
 for_each = var.timeouts != null ? [var.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 update = try(timeouts.value.update, null)
 delete = try(timeouts.value.delete, null)
 }
 }
}
