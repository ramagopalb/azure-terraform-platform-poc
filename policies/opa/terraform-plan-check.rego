# =============================================================================
# OPA Policy — Terraform Plan Validation
# Validates Terraform plan JSON output (terraform show -json) to enforce:
#   1. All resources must have required tags
#   2. AKS clusters must use at least 2 nodes
#   3. No public IPs on AKS API server
#   4. Storage accounts must enforce HTTPS
#   5. NSGs must not have open 0.0.0.0/0 ingress on sensitive ports
# =============================================================================

package terraform.plan

import rego.v1

# ---------------------------------------------------------------------------
# 1. Required tags on all taggable resources
# ---------------------------------------------------------------------------
required_tags := {"Environment", "Project", "ManagedBy"}

deny contains msg if {
    some resource in input.resource_changes
    resource.change.actions[_] != "delete"

    # Only check resources that support tags
    resource.change.after.tags != null
    provided := {tag | resource.change.after.tags[tag]}
    missing := required_tags - provided
    count(missing) > 0

    msg := sprintf(
        "Resource '%s' (%s) is missing required tags: %v",
        [resource.address, resource.type, missing],
    )
}

# ---------------------------------------------------------------------------
# 2. AKS minimum node count
# ---------------------------------------------------------------------------
deny contains msg if {
    some resource in input.resource_changes
    resource.type == "azurerm_kubernetes_cluster"
    resource.change.actions[_] != "delete"

    some pool in resource.change.after.default_node_pool
    pool.min_count < 2

    msg := sprintf(
        "AKS cluster '%s' system pool min_count must be >= 2 (got %d)",
        [resource.address, pool.min_count],
    )
}

# ---------------------------------------------------------------------------
# 3. AKS API server must not be public (if private cluster config exists)
# ---------------------------------------------------------------------------
warn contains msg if {
    some resource in input.resource_changes
    resource.type == "azurerm_kubernetes_cluster"
    resource.change.actions[_] != "delete"

    not resource.change.after.private_cluster_enabled

    msg := sprintf(
        "AKS cluster '%s' does not have private_cluster_enabled — consider restricting API server access",
        [resource.address],
    )
}

# ---------------------------------------------------------------------------
# 4. Storage accounts must enforce HTTPS
# ---------------------------------------------------------------------------
deny contains msg if {
    some resource in input.resource_changes
    resource.type == "azurerm_storage_account"
    resource.change.actions[_] != "delete"

    resource.change.after.enable_https_traffic_only == false

    msg := sprintf(
        "Storage account '%s' must enforce HTTPS-only traffic",
        [resource.address],
    )
}

# ---------------------------------------------------------------------------
# 5. NSG rules must not allow 0.0.0.0/0 ingress on SSH/RDP
# ---------------------------------------------------------------------------
sensitive_ports := {22, 3389}

deny contains msg if {
    some resource in input.resource_changes
    resource.type == "azurerm_network_security_rule"
    resource.change.actions[_] != "delete"

    resource.change.after.direction == "Inbound"
    resource.change.after.access == "Allow"
    resource.change.after.source_address_prefix == "*"

    port := to_number(resource.change.after.destination_port_range)
    port in sensitive_ports

    msg := sprintf(
        "NSG rule '%s' allows unrestricted inbound access on port %d",
        [resource.address, port],
    )
}

# ---------------------------------------------------------------------------
# Summary helpers
# ---------------------------------------------------------------------------
compliant if {
    count(deny) == 0
}

warnings := warn
