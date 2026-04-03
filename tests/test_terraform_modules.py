"""
Terraform Module Structure Tests
=================================
Validates that each Terraform module has the expected structure, required
variables, outputs, and resource definitions.  These are static analysis
tests — they parse .tf files as text rather than running Terraform.
"""

import os
import re

import pytest

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
PROJECT_ROOT = os.path.normpath(
    os.path.join(os.path.dirname(__file__), os.pardir)
)
MODULES_DIR = os.path.join(PROJECT_ROOT, "terraform", "modules")


def _read(module: str, filename: str) -> str:
    path = os.path.join(MODULES_DIR, module, filename)
    with open(path, encoding="utf-8") as f:
        return f.read()


def _extract_blocks(content: str, block_type: str) -> list[str]:
    """Return a list of block names for a given HCL block type.

    Matches patterns like:
        variable "cluster_name" {
        resource "azurerm_kubernetes_cluster" "this" {
        output "cluster_id" {
    """
    pattern = rf'{block_type}\s+"([^"]+)"'
    return re.findall(pattern, content)


# ===== AKS Module ============================================================

class TestAKSModule:

    def test_main_tf_exists(self):
        assert os.path.isfile(os.path.join(MODULES_DIR, "aks", "main.tf"))

    def test_defines_aks_cluster_resource(self):
        content = _read("aks", "main.tf")
        resources = _extract_blocks(content, "resource")
        assert "azurerm_kubernetes_cluster" in resources

    def test_defines_diagnostic_setting(self):
        content = _read("aks", "main.tf")
        resources = _extract_blocks(content, "resource")
        assert "azurerm_monitor_diagnostic_setting" in resources

    def test_has_required_variables(self):
        content = _read("aks", "variables.tf")
        variables = _extract_blocks(content, "variable")
        required = [
            "cluster_name",
            "location",
            "resource_group_name",
            "aks_subnet_id",
            "log_analytics_workspace_id",
        ]
        for var in required:
            assert var in variables, f"Missing required variable: {var}"

    def test_has_required_outputs(self):
        content = _read("aks", "outputs.tf")
        outputs = _extract_blocks(content, "output")
        required = ["cluster_id", "cluster_name", "kube_config_raw"]
        for out in required:
            assert out in outputs, f"Missing required output: {out}"

    def test_uses_azurerm_provider(self):
        content = _read("aks", "main.tf")
        assert "hashicorp/azurerm" in content

    def test_enables_auto_scaling(self):
        content = _read("aks", "main.tf")
        assert "enable_auto_scaling" in content
        assert "true" in content.lower()

    def test_network_profile_uses_azure_cni(self):
        content = _read("aks", "main.tf")
        assert 'network_plugin' in content
        assert '"azure"' in content


# ===== Networking Module =====================================================

class TestNetworkingModule:

    def test_main_tf_exists(self):
        assert os.path.isfile(os.path.join(MODULES_DIR, "networking", "main.tf"))

    def test_defines_vnet(self):
        content = _read("networking", "main.tf")
        resources = _extract_blocks(content, "resource")
        assert "azurerm_virtual_network" in resources

    def test_defines_nsg(self):
        content = _read("networking", "main.tf")
        resources = _extract_blocks(content, "resource")
        assert "azurerm_network_security_group" in resources

    def test_defines_subnets(self):
        content = _read("networking", "main.tf")
        resources = _extract_blocks(content, "resource")
        assert "azurerm_subnet" in resources

    def test_has_required_variables(self):
        content = _read("networking", "variables.tf")
        variables = _extract_blocks(content, "variable")
        required = ["vnet_name", "location", "resource_group_name"]
        for var in required:
            assert var in variables, f"Missing required variable: {var}"

    def test_has_required_outputs(self):
        content = _read("networking", "outputs.tf")
        outputs = _extract_blocks(content, "output")
        required = ["vnet_id", "aks_subnet_id"]
        for out in required:
            assert out in outputs, f"Missing required output: {out}"


# ===== Monitoring Module =====================================================

class TestMonitoringModule:

    def test_main_tf_exists(self):
        assert os.path.isfile(os.path.join(MODULES_DIR, "monitoring", "main.tf"))

    def test_defines_log_analytics_workspace(self):
        content = _read("monitoring", "main.tf")
        resources = _extract_blocks(content, "resource")
        assert "azurerm_log_analytics_workspace" in resources

    def test_defines_action_group(self):
        content = _read("monitoring", "main.tf")
        resources = _extract_blocks(content, "resource")
        assert "azurerm_monitor_action_group" in resources

    def test_has_required_variables(self):
        content = _read("monitoring", "variables.tf")
        variables = _extract_blocks(content, "variable")
        required = ["workspace_name", "location", "resource_group_name", "notification_email"]
        for var in required:
            assert var in variables, f"Missing required variable: {var}"

    def test_has_required_outputs(self):
        content = _read("monitoring", "outputs.tf")
        outputs = _extract_blocks(content, "output")
        required = ["workspace_id", "workspace_name"]
        for out in required:
            assert out in outputs, f"Missing required output: {out}"


# ===== Dev Environment =======================================================

class TestDevEnvironment:

    def test_main_tf_exists(self):
        env_dir = os.path.join(PROJECT_ROOT, "terraform", "environments", "dev")
        assert os.path.isfile(os.path.join(env_dir, "main.tf"))

    def test_uses_all_modules(self):
        path = os.path.join(PROJECT_ROOT, "terraform", "environments", "dev", "main.tf")
        with open(path, encoding="utf-8") as f:
            content = f.read()
        for module_name in ("aks", "networking", "monitoring"):
            assert f"modules/{module_name}" in content, (
                f"Dev environment must use the {module_name} module"
            )

    def test_tfvars_has_required_values(self):
        path = os.path.join(
            PROJECT_ROOT, "terraform", "environments", "dev", "terraform.tfvars"
        )
        with open(path, encoding="utf-8") as f:
            content = f.read()
        for key in ("subscription_id", "project_name", "location"):
            assert key in content, f"terraform.tfvars must define {key}"
