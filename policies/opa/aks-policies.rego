# =============================================================================
# OPA Policies for AKS — Kubernetes Admission Control
# Enforces:
#   1. Required labels on all workloads
#   2. Resource requests & limits on all containers
#   3. Deny privileged containers
#   4. Deny host networking
#   5. Require non-root security context
# =============================================================================

package kubernetes.admission

import rego.v1

# ---------------------------------------------------------------------------
# 1. Required labels
# ---------------------------------------------------------------------------
required_labels := {"app.kubernetes.io/name", "app.kubernetes.io/version", "team"}

deny contains msg if {
    input.kind == "Deployment"
    provided := {label | input.metadata.labels[label]}
    missing := required_labels - provided
    count(missing) > 0
    msg := sprintf("Deployment '%s' is missing required labels: %v", [input.metadata.name, missing])
}

deny contains msg if {
    input.kind == "Deployment"
    some container in input.spec.template.spec.containers
    provided := {label | input.spec.template.metadata.labels[label]}
    missing := required_labels - provided
    count(missing) > 0
    msg := sprintf("Pod template in Deployment '%s' is missing required labels: %v", [input.metadata.name, missing])
}

# ---------------------------------------------------------------------------
# 2. Resource requests and limits
# ---------------------------------------------------------------------------
deny contains msg if {
    input.kind == "Deployment"
    some container in input.spec.template.spec.containers
    not container.resources.requests
    msg := sprintf("Container '%s' in Deployment '%s' must define resource requests", [container.name, input.metadata.name])
}

deny contains msg if {
    input.kind == "Deployment"
    some container in input.spec.template.spec.containers
    not container.resources.limits
    msg := sprintf("Container '%s' in Deployment '%s' must define resource limits", [container.name, input.metadata.name])
}

deny contains msg if {
    input.kind == "Deployment"
    some container in input.spec.template.spec.containers
    not container.resources.limits.memory
    msg := sprintf("Container '%s' in Deployment '%s' must define a memory limit", [container.name, input.metadata.name])
}

# ---------------------------------------------------------------------------
# 3. Deny privileged containers
# ---------------------------------------------------------------------------
deny contains msg if {
    input.kind == "Deployment"
    some container in input.spec.template.spec.containers
    container.securityContext.privileged == true
    msg := sprintf("Container '%s' in Deployment '%s' must not run as privileged", [container.name, input.metadata.name])
}

# ---------------------------------------------------------------------------
# 4. Deny host networking
# ---------------------------------------------------------------------------
deny contains msg if {
    input.kind == "Deployment"
    input.spec.template.spec.hostNetwork == true
    msg := sprintf("Deployment '%s' must not use host networking", [input.metadata.name])
}

# ---------------------------------------------------------------------------
# 5. Require non-root security context
# ---------------------------------------------------------------------------
deny contains msg if {
    input.kind == "Deployment"
    some container in input.spec.template.spec.containers
    not container.securityContext.runAsNonRoot
    msg := sprintf("Container '%s' in Deployment '%s' must set runAsNonRoot: true", [container.name, input.metadata.name])
}

# ---------------------------------------------------------------------------
# Helper: check if a resource is compliant (no denials)
# ---------------------------------------------------------------------------
compliant if {
    count(deny) == 0
}
