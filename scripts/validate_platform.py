#!/usr/bin/env python3
"""
Platform Validation Script
==========================
Validates that the POC project structure is complete and all key artefacts
are present and well-formed.  Run with:

    python scripts/validate_platform.py

Or via pytest:

    pytest scripts/validate_platform.py -v
"""

import json
import os
import sys

import yaml

# ---------------------------------------------------------------------------
# Resolve project root (two levels up from this script)
# ---------------------------------------------------------------------------
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.dirname(SCRIPT_DIR)


def _path(*parts: str) -> str:
    return os.path.join(PROJECT_ROOT, *parts)


# ===== Terraform Module Checks ==============================================

def test_aks_module_has_required_files():
    """AKS module must contain main.tf, variables.tf, and outputs.tf."""
    module_dir = _path("terraform", "modules", "aks")
    for filename in ("main.tf", "variables.tf", "outputs.tf"):
        filepath = os.path.join(module_dir, filename)
        assert os.path.isfile(filepath), f"Missing {filepath}"


def test_networking_module_has_required_files():
    """Networking module must contain main.tf, variables.tf, and outputs.tf."""
    module_dir = _path("terraform", "modules", "networking")
    for filename in ("main.tf", "variables.tf", "outputs.tf"):
        filepath = os.path.join(module_dir, filename)
        assert os.path.isfile(filepath), f"Missing {filepath}"


def test_monitoring_module_has_required_files():
    """Monitoring module must contain main.tf, variables.tf, and outputs.tf."""
    module_dir = _path("terraform", "modules", "monitoring")
    for filename in ("main.tf", "variables.tf", "outputs.tf"):
        filepath = os.path.join(module_dir, filename)
        assert os.path.isfile(filepath), f"Missing {filepath}"


def test_dev_environment_has_required_files():
    """Dev environment must contain main.tf, variables.tf, terraform.tfvars."""
    env_dir = _path("terraform", "environments", "dev")
    for filename in ("main.tf", "variables.tf", "terraform.tfvars"):
        filepath = os.path.join(env_dir, filename)
        assert os.path.isfile(filepath), f"Missing {filepath}"


def test_aks_main_uses_azurerm_provider():
    """AKS module main.tf must reference azurerm provider."""
    filepath = _path("terraform", "modules", "aks", "main.tf")
    content = open(filepath, encoding="utf-8").read()
    assert "azurerm" in content, "AKS main.tf must use azurerm provider"
    assert "azurerm_kubernetes_cluster" in content, "AKS main.tf must define azurerm_kubernetes_cluster"


def test_networking_main_has_vnet_and_nsg():
    """Networking module must define VNet and NSG resources."""
    filepath = _path("terraform", "modules", "networking", "main.tf")
    content = open(filepath, encoding="utf-8").read()
    assert "azurerm_virtual_network" in content, "Must define azurerm_virtual_network"
    assert "azurerm_network_security_group" in content, "Must define azurerm_network_security_group"


# ===== OPA Policy Checks ====================================================

def test_opa_aks_policies_exist():
    """AKS OPA policies file must exist and contain deny rules."""
    filepath = _path("policies", "opa", "aks-policies.rego")
    assert os.path.isfile(filepath), f"Missing {filepath}"
    content = open(filepath, encoding="utf-8").read()
    assert "deny" in content, "aks-policies.rego must contain deny rules"
    assert "privileged" in content.lower(), "Must check for privileged containers"


def test_opa_terraform_plan_policies_exist():
    """Terraform plan OPA policies must exist and check for required tags."""
    filepath = _path("policies", "opa", "terraform-plan-check.rego")
    assert os.path.isfile(filepath), f"Missing {filepath}"
    content = open(filepath, encoding="utf-8").read()
    assert "deny" in content, "terraform-plan-check.rego must contain deny rules"
    assert "tags" in content.lower(), "Must validate resource tags"


# ===== Observability Checks ==================================================

def test_prometheus_rules_are_valid_yaml():
    """Prometheus rules file must be valid YAML with groups key."""
    filepath = _path("observability", "prometheus", "prometheus-rules.yaml")
    assert os.path.isfile(filepath), f"Missing {filepath}"
    with open(filepath, encoding="utf-8") as f:
        data = yaml.safe_load(f)
    assert "groups" in data, "Prometheus rules must have 'groups' key"
    assert len(data["groups"]) > 0, "Must have at least one rule group"


def test_prometheus_rules_have_recording_and_alerting():
    """Prometheus rules must include both recording and alerting rules."""
    filepath = _path("observability", "prometheus", "prometheus-rules.yaml")
    with open(filepath, encoding="utf-8") as f:
        data = yaml.safe_load(f)

    has_record = False
    has_alert = False
    for group in data["groups"]:
        for rule in group.get("rules", []):
            if "record" in rule:
                has_record = True
            if "alert" in rule:
                has_alert = True

    assert has_record, "Must have at least one recording rule"
    assert has_alert, "Must have at least one alerting rule"


def test_grafana_platform_overview_is_valid_json():
    """Platform overview dashboard must be valid JSON with required structure."""
    filepath = _path("observability", "grafana", "dashboards", "platform-overview.json")
    assert os.path.isfile(filepath), f"Missing {filepath}"
    with open(filepath, encoding="utf-8") as f:
        data = json.load(f)
    assert "dashboard" in data, "Must have 'dashboard' key"
    assert "panels" in data["dashboard"], "Dashboard must have panels"
    assert len(data["dashboard"]["panels"]) > 0, "Must have at least one panel"


def test_grafana_slo_tracking_is_valid_json():
    """SLO tracking dashboard must be valid JSON with required structure."""
    filepath = _path("observability", "grafana", "dashboards", "slo-tracking.json")
    assert os.path.isfile(filepath), f"Missing {filepath}"
    with open(filepath, encoding="utf-8") as f:
        data = json.load(f)
    assert "dashboard" in data, "Must have 'dashboard' key"
    assert "panels" in data["dashboard"], "Dashboard must have panels"


# ===== CI/CD Checks ==========================================================

def test_terraform_workflow_exists():
    """Terraform GitHub Actions workflow must exist."""
    filepath = _path("ci-cd", "github-actions", "terraform-plan-apply.yml")
    assert os.path.isfile(filepath), f"Missing {filepath}"


def test_container_workflow_exists():
    """Container build/deploy workflow must exist."""
    filepath = _path("ci-cd", "github-actions", "container-build-deploy.yml")
    assert os.path.isfile(filepath), f"Missing {filepath}"


# ===== Entry Point ===========================================================

if __name__ == "__main__":
    # Collect all test functions and run them
    test_functions = [v for k, v in globals().items() if k.startswith("test_")]
    passed = 0
    failed = 0

    for fn in test_functions:
        try:
            fn()
            print(f"  PASS  {fn.__name__}")
            passed += 1
        except AssertionError as e:
            print(f"  FAIL  {fn.__name__}: {e}")
            failed += 1

    print(f"\n{passed} passed, {failed} failed, {passed + failed} total")
    sys.exit(1 if failed else 0)
