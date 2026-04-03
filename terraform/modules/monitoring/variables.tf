###############################################################################
# Monitoring Module — Input Variables
###############################################################################

variable "workspace_name" {
  description = "Name of the Log Analytics workspace"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "retention_days" {
  description = "Data retention in days"
  type        = number
  default     = 30
}

variable "notification_email" {
  description = "Email address for alert notifications"
  type        = string
}

variable "webhook_url" {
  description = "Webhook URL for Slack/PagerDuty notifications (empty to skip)"
  type        = string
  default     = ""
}

variable "aks_cluster_id" {
  description = "AKS cluster resource ID for metric alerts (empty to skip)"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
