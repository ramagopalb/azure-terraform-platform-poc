###############################################################################
# AKS Cluster Module
# Provisions an Azure Kubernetes Service cluster with:
#   - System node pool (auto-scaling)
#   - VNet integration via existing subnet
#   - Azure Monitor diagnostic settings
#   - Key Vault integration for workload identity secrets
###############################################################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
}

# ---------------------------------------------------------------------------
# AKS Cluster
# ---------------------------------------------------------------------------
resource "azurerm_kubernetes_cluster" "this" {
  name                = var.cluster_name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.dns_prefix
  kubernetes_version  = var.kubernetes_version

  default_node_pool {
    name                = "system"
    vm_size             = var.system_node_vm_size
    enable_auto_scaling = true
    min_count           = var.system_node_min_count
    max_count           = var.system_node_max_count
    os_disk_size_gb     = var.os_disk_size_gb
    vnet_subnet_id      = var.aks_subnet_id
    zones               = var.availability_zones

    node_labels = merge(
      { "nodepool" = "system" },
      var.default_node_labels,
    )
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = "azure"
    network_policy    = "calico"
    load_balancer_sku = "standard"
    service_cidr      = var.service_cidr
    dns_service_ip    = var.dns_service_ip
  }

  oms_agent {
    log_analytics_workspace_id = var.log_analytics_workspace_id
  }

  key_vault_secrets_provider {
    secret_rotation_enabled  = true
    secret_rotation_interval = "2m"
  }

  azure_active_directory_role_based_access_control {
    managed            = true
    azure_rbac_enabled = true
  }

  tags = var.tags
}

# ---------------------------------------------------------------------------
# Diagnostic Settings — stream AKS logs to Log Analytics
# ---------------------------------------------------------------------------
resource "azurerm_monitor_diagnostic_setting" "aks" {
  name                       = "${var.cluster_name}-diag"
  target_resource_id         = azurerm_kubernetes_cluster.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category = "kube-apiserver"
  }

  enabled_log {
    category = "kube-controller-manager"
  }

  enabled_log {
    category = "kube-scheduler"
  }

  enabled_log {
    category = "kube-audit"
  }

  enabled_log {
    category = "cluster-autoscaler"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

# ---------------------------------------------------------------------------
# Key Vault Access Policy — let AKS managed identity read secrets
# ---------------------------------------------------------------------------
resource "azurerm_key_vault_access_policy" "aks_secrets" {
  count = var.key_vault_id != "" ? 1 : 0

  key_vault_id = var.key_vault_id
  tenant_id    = azurerm_kubernetes_cluster.this.identity[0].tenant_id
  object_id    = azurerm_kubernetes_cluster.this.identity[0].principal_id

  secret_permissions = [
    "Get",
    "List",
  ]
}
