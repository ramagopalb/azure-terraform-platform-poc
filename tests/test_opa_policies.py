"""
OPA Policy Tests
================
Validates that the OPA Rego policy files:
  - Exist and are non-empty
  - Contain expected package declarations
  - Define deny rules
  - Reference expected patterns (labels, tags, privileged, etc.)
"""

import os

import pytest

PROJECT_ROOT = os.path.normpath(
    os.path.join(os.path.dirname(__file__), os.pardir)
)
POLICIES_DIR = os.path.join(PROJECT_ROOT, "policies", "opa")


def _read_policy(filename: str) -> str:
    path = os.path.join(POLICIES_DIR, filename)
    with open(path, encoding="utf-8") as f:
        return f.read()


# ===== AKS Policies ==========================================================

class TestAKSPolicies:

    @pytest.fixture(autouse=True)
    def load_policy(self):
        self.content = _read_policy("aks-policies.rego")

    def test_file_exists(self):
        assert os.path.isfile(os.path.join(POLICIES_DIR, "aks-policies.rego"))

    def test_has_package_declaration(self):
        assert "package" in self.content
        assert "kubernetes.admission" in self.content

    def test_defines_deny_rules(self):
        assert "deny" in self.content

    def test_checks_required_labels(self):
        assert "required_labels" in self.content
        assert "app.kubernetes.io/name" in self.content

    def test_denies_privileged_containers(self):
        assert "privileged" in self.content.lower()

    def test_checks_resource_limits(self):
        assert "resources" in self.content
        assert "limits" in self.content

    def test_denies_host_networking(self):
        assert "hostNetwork" in self.content

    def test_requires_non_root(self):
        assert "runAsNonRoot" in self.content

    def test_has_compliant_helper(self):
        assert "compliant" in self.content


# ===== Terraform Plan Policies ================================================

class TestTerraformPlanPolicies:

    @pytest.fixture(autouse=True)
    def load_policy(self):
        self.content = _read_policy("terraform-plan-check.rego")

    def test_file_exists(self):
        assert os.path.isfile(os.path.join(POLICIES_DIR, "terraform-plan-check.rego"))

    def test_has_package_declaration(self):
        assert "package" in self.content
        assert "terraform.plan" in self.content

    def test_defines_deny_rules(self):
        assert "deny" in self.content

    def test_checks_required_tags(self):
        assert "required_tags" in self.content
        assert "Environment" in self.content
        assert "ManagedBy" in self.content

    def test_validates_aks_min_nodes(self):
        assert "min_count" in self.content
        assert "azurerm_kubernetes_cluster" in self.content

    def test_checks_nsg_rules(self):
        assert "sensitive_ports" in self.content

    def test_checks_https_enforcement(self):
        assert "https" in self.content.lower()

    def test_has_compliant_helper(self):
        assert "compliant" in self.content
