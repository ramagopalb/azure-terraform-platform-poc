# Azure Platform Engineering -- Terraform + Observability POC

Production-grade reference architecture demonstrating how a Platform Engineering
team delivers self-service Azure infrastructure through Terraform modules,
GitOps-driven CI/CD, SLO-based observability, and policy-as-code guardrails.

---

## Architecture Overview

```
                        +---------------------+
                        |   GitHub Actions     |
                        |  (Plan / Apply /     |
                        |   OPA Gate)          |
                        +----------+----------+
                                   |
                    +--------------+--------------+
                    |                             |
            +-------v--------+          +--------v--------+
            | Terraform Core |          | Container Build |
            | (azurerm)      |          | Trivy Scan      |
            +-------+--------+          | Helm Deploy     |
                    |                   +-----------------+
       +------------+------------+
       |            |            |
+------v---+ +-----v------+ +---v---------+
| AKS      | | Networking | | Monitoring  |
| Module   | | Module     | | Module      |
+------+---+ +-----+------+ +---+---------+
       |            |            |
       +------------+------------+
                    |
          +---------v----------+
          |  Azure Subscription |
          |  (Dev / Staging /   |
          |   Production)       |
          +--------------------+

Observability Stack:
  Prometheus  -->  Alertmanager  -->  PagerDuty / Slack
  Grafana     -->  SLO Dashboards, Platform Health
  Azure Monitor + Log Analytics Workspace

Policy-as-Code:
  OPA / Conftest  -->  Terraform Plan Validation
                  -->  Kubernetes Admission (labels, limits, no-privileged)
```

## What This Demonstrates

| Capability | Implementation |
|---|---|
| **Azure AKS Terraform Modules** | Reusable modules for AKS, VNet/NSG, and Azure Monitor with environment composition |
| **CI/CD Pipeline** | GitHub Actions workflows for Terraform plan/apply with approval gates, plus container build, Trivy scan, and Helm deploy |
| **SLO-Driven Observability** | Prometheus recording/alerting rules with multi-window burn-rate alerts and error-budget tracking; Grafana dashboards for platform health and SLO tracking |
| **OPA Policy Gates** | Rego policies that enforce Kubernetes best practices (required labels, resource limits, deny privileged) and validate Terraform plans before apply |
| **Environment Composition** | Dev environment wiring that consumes all modules with a single `terraform.tfvars` |

## Quick Start

### Prerequisites

- Terraform >= 1.5
- Azure CLI (`az login`)
- Python >= 3.9
- OPA CLI (for local policy testing)

### 1. Validate the project structure

```bash
pip install -r requirements.txt
python scripts/validate_platform.py
```

### 2. Run all tests

```bash
pytest tests/ -v
```

### 3. Plan the dev environment

```bash
cd terraform/environments/dev
terraform init
terraform plan -var-file=terraform.tfvars
```

### 4. Check OPA policies against a Terraform plan

```bash
terraform show -json tfplan.binary > tfplan.json
conftest test tfplan.json -p policies/opa/
```

## Directory Structure

```
azure-terraform-platform-poc/
|-- README.md
|-- requirements.txt
|-- terraform/
|   |-- modules/
|   |   |-- aks/            # AKS cluster with VNet integration, Key Vault, diagnostics
|   |   |-- networking/     # VNet, subnets, NSGs
|   |   |-- monitoring/     # Azure Monitor + Log Analytics
|   |-- environments/
|       |-- dev/            # Dev environment composition
|-- observability/
|   |-- prometheus/
|   |   |-- prometheus-rules.yaml   # SLO burn-rate alerting rules
|   |-- grafana/
|       |-- dashboards/
|           |-- platform-overview.json   # Platform health dashboard
|           |-- slo-tracking.json        # SLO tracking dashboard
|-- ci-cd/
|   |-- github-actions/
|       |-- terraform-plan-apply.yml     # Terraform CI/CD with OPA gate
|       |-- container-build-deploy.yml   # Build, scan, deploy
|-- policies/
|   |-- opa/
|       |-- aks-policies.rego            # K8s admission policies
|       |-- terraform-plan-check.rego    # Terraform plan validation
|-- scripts/
|   |-- validate_platform.py            # Platform structure validator
|-- tests/
    |-- test_terraform_modules.py
    |-- test_opa_policies.py
    |-- test_observability.py
```

## Technologies

- **Infrastructure:** Terraform (azurerm provider), Azure AKS, VNet, NSG, Key Vault, Azure Monitor
- **CI/CD:** GitHub Actions, Helm, Trivy
- **Observability:** Prometheus, Grafana, Azure Log Analytics
- **Policy-as-Code:** Open Policy Agent (OPA), Conftest
- **Testing:** pytest, PyYAML

## Author

Ram Gopal Reddy Basireddy
