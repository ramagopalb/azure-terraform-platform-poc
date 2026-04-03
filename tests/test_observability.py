"""
Observability Artefact Tests
=============================
Validates Prometheus rules and Grafana dashboards for structural correctness.
"""

import json
import os

import pytest
import yaml

PROJECT_ROOT = os.path.normpath(
    os.path.join(os.path.dirname(__file__), os.pardir)
)
PROMETHEUS_DIR = os.path.join(PROJECT_ROOT, "observability", "prometheus")
GRAFANA_DIR = os.path.join(PROJECT_ROOT, "observability", "grafana", "dashboards")


# ===== Prometheus Rules ======================================================

class TestPrometheusRules:

    @pytest.fixture(autouse=True)
    def load_rules(self):
        path = os.path.join(PROMETHEUS_DIR, "prometheus-rules.yaml")
        with open(path, encoding="utf-8") as f:
            self.data = yaml.safe_load(f)

    def test_is_valid_yaml(self):
        assert self.data is not None

    def test_has_groups_key(self):
        assert "groups" in self.data

    def test_groups_is_list(self):
        assert isinstance(self.data["groups"], list)

    def test_has_at_least_two_groups(self):
        assert len(self.data["groups"]) >= 2, "Should have recording + alerting groups"

    def test_each_group_has_name(self):
        for group in self.data["groups"]:
            assert "name" in group, "Each rule group must have a name"

    def test_each_group_has_rules(self):
        for group in self.data["groups"]:
            assert "rules" in group, f"Group '{group.get('name')}' must have rules"
            assert len(group["rules"]) > 0

    def test_has_recording_rules(self):
        records = []
        for group in self.data["groups"]:
            for rule in group.get("rules", []):
                if "record" in rule:
                    records.append(rule["record"])
        assert len(records) > 0, "Must have at least one recording rule"

    def test_has_alerting_rules(self):
        alerts = []
        for group in self.data["groups"]:
            for rule in group.get("rules", []):
                if "alert" in rule:
                    alerts.append(rule["alert"])
        assert len(alerts) > 0, "Must have at least one alerting rule"

    def test_alerting_rules_have_severity_labels(self):
        for group in self.data["groups"]:
            for rule in group.get("rules", []):
                if "alert" in rule:
                    labels = rule.get("labels", {})
                    assert "severity" in labels, (
                        f"Alert '{rule['alert']}' must have a severity label"
                    )

    def test_alerting_rules_have_annotations(self):
        for group in self.data["groups"]:
            for rule in group.get("rules", []):
                if "alert" in rule:
                    annotations = rule.get("annotations", {})
                    assert "summary" in annotations, (
                        f"Alert '{rule['alert']}' must have a summary annotation"
                    )

    def test_recording_rules_have_expr(self):
        for group in self.data["groups"]:
            for rule in group.get("rules", []):
                if "record" in rule:
                    assert "expr" in rule, (
                        f"Recording rule '{rule['record']}' must have an expr"
                    )

    def test_burn_rate_alert_exists(self):
        alert_names = []
        for group in self.data["groups"]:
            for rule in group.get("rules", []):
                if "alert" in rule:
                    alert_names.append(rule["alert"])
        assert any("BurnRate" in name for name in alert_names), (
            "Must have at least one burn-rate alert"
        )


# ===== Grafana Dashboards ====================================================

class TestPlatformOverviewDashboard:

    @pytest.fixture(autouse=True)
    def load_dashboard(self):
        path = os.path.join(GRAFANA_DIR, "platform-overview.json")
        with open(path, encoding="utf-8") as f:
            self.data = json.load(f)

    def test_is_valid_json(self):
        assert self.data is not None

    def test_has_dashboard_key(self):
        assert "dashboard" in self.data

    def test_has_title(self):
        assert "title" in self.data["dashboard"]
        assert len(self.data["dashboard"]["title"]) > 0

    def test_has_panels(self):
        panels = self.data["dashboard"].get("panels", [])
        assert len(panels) > 0

    def test_panels_have_ids(self):
        for panel in self.data["dashboard"]["panels"]:
            assert "id" in panel

    def test_panels_have_titles(self):
        for panel in self.data["dashboard"]["panels"]:
            assert "title" in panel
            assert len(panel["title"]) > 0

    def test_panels_have_types(self):
        for panel in self.data["dashboard"]["panels"]:
            assert "type" in panel

    def test_panels_have_targets(self):
        for panel in self.data["dashboard"]["panels"]:
            assert "targets" in panel
            assert len(panel["targets"]) > 0

    def test_has_template_variables(self):
        templating = self.data["dashboard"].get("templating", {})
        variables = templating.get("list", [])
        assert len(variables) > 0, "Dashboard should have template variables"


class TestSLOTrackingDashboard:

    @pytest.fixture(autouse=True)
    def load_dashboard(self):
        path = os.path.join(GRAFANA_DIR, "slo-tracking.json")
        with open(path, encoding="utf-8") as f:
            self.data = json.load(f)

    def test_is_valid_json(self):
        assert self.data is not None

    def test_has_dashboard_key(self):
        assert "dashboard" in self.data

    def test_has_title(self):
        assert self.data["dashboard"]["title"] == "SLO Tracking"

    def test_has_panels(self):
        panels = self.data["dashboard"].get("panels", [])
        assert len(panels) > 0

    def test_has_error_budget_panel(self):
        panels = self.data["dashboard"]["panels"]
        titles = [p.get("title", "") for p in panels]
        assert any("Error Budget" in t for t in titles), (
            "Must have an error budget panel"
        )

    def test_has_burn_rate_panel(self):
        panels = self.data["dashboard"]["panels"]
        titles = [p.get("title", "") for p in panels]
        assert any("Burn Rate" in t for t in titles), (
            "Must have a burn rate panel"
        )

    def test_has_slo_target_variable(self):
        templating = self.data["dashboard"].get("templating", {})
        variables = templating.get("list", [])
        var_names = [v.get("name", "") for v in variables]
        assert "slo_target" in var_names, "Must have an slo_target template variable"
