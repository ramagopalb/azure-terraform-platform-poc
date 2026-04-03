###############################################################################
# Monitoring Module
# Provisions:
#   - Log Analytics Workspace
#   - Azure Monitor Action Group (email + webhook)
#   - Metric Alerts for AKS node CPU and memory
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
# Log Analytics Workspace
# ---------------------------------------------------------------------------
resource "azurerm_log_analytics_workspace" "this" {
  name                = var.workspace_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.retention_days

  tags = var.tags
}

# ---------------------------------------------------------------------------
# Log Analytics Solution — Container Insights
# ---------------------------------------------------------------------------
resource "azurerm_log_analytics_solution" "containers" {
  solution_name         = "ContainerInsights"
  location              = var.location
  resource_group_name   = var.resource_group_name
  workspace_resource_id = azurerm_log_analytics_workspace.this.id
  workspace_name        = azurerm_log_analytics_workspace.this.name

  plan {
    publisher = "Microsoft"
    product   = "OMSGallery/ContainerInsights"
  }
}

# ---------------------------------------------------------------------------
# Action Group — Platform Team Notifications
# ---------------------------------------------------------------------------
resource "azurerm_monitor_action_group" "platform" {
  name                = "${var.workspace_name}-platform-ag"
  resource_group_name = var.resource_group_name
  short_name          = "platnotify"

  email_receiver {
    name                    = "platform-team"
    email_address           = var.notification_email
    use_common_alert_schema = true
  }

  dynamic "webhook_receiver" {
    for_each = var.webhook_url != "" ? [1] : []
    content {
      name        = "slack-webhook"
      service_uri = var.webhook_url
    }
  }

  tags = var.tags
}

# ---------------------------------------------------------------------------
# Metric Alert — AKS Node CPU > 80%
# ---------------------------------------------------------------------------
resource "azurerm_monitor_metric_alert" "aks_cpu" {
  count = var.aks_cluster_id != "" ? 1 : 0

  name                = "aks-node-cpu-high"
  resource_group_name = var.resource_group_name
  scopes              = [var.aks_cluster_id]
  description         = "AKS node CPU utilisation exceeds 80% for 5 minutes"
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Insights.Container/nodes"
    metric_name      = "cpuUsagePercentage"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.platform.id
  }

  tags = var.tags
}

# ---------------------------------------------------------------------------
# Metric Alert — AKS Node Memory > 85%
# ---------------------------------------------------------------------------
resource "azurerm_monitor_metric_alert" "aks_memory" {
  count = var.aks_cluster_id != "" ? 1 : 0

  name                = "aks-node-memory-high"
  resource_group_name = var.resource_group_name
  scopes              = [var.aks_cluster_id]
  description         = "AKS node memory utilisation exceeds 85% for 5 minutes"
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Insights.Container/nodes"
    metric_name      = "memoryWorkingSetPercentage"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 85
  }

  action {
    action_group_id = azurerm_monitor_action_group.platform.id
  }

  tags = var.tags
}
