###############################################################################
# Monitoring Module — Outputs
###############################################################################

output "workspace_id" {
  description = "Resource ID of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.this.id
}

output "workspace_name" {
  description = "Name of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.this.name
}

output "workspace_primary_key" {
  description = "Primary shared key for the workspace"
  value       = azurerm_log_analytics_workspace.this.primary_shared_key
  sensitive   = true
}

output "action_group_id" {
  description = "Resource ID of the platform action group"
  value       = azurerm_monitor_action_group.platform.id
}
