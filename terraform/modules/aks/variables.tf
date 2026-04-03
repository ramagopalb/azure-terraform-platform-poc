###############################################################################
# AKS Module — Input Variables
###############################################################################

variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
}

variable "location" {
  description = "Azure region for the cluster"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "dns_prefix" {
  description = "DNS prefix for the AKS cluster"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version (e.g. 1.28)"
  type        = string
  default     = "1.28"
}

variable "system_node_vm_size" {
  description = "VM size for the system node pool"
  type        = string
  default     = "Standard_D4s_v5"
}

variable "system_node_min_count" {
  description = "Minimum node count for auto-scaling"
  type        = number
  default     = 2
}

variable "system_node_max_count" {
  description = "Maximum node count for auto-scaling"
  type        = number
  default     = 5
}

variable "os_disk_size_gb" {
  description = "OS disk size in GB for system nodes"
  type        = number
  default     = 128
}

variable "aks_subnet_id" {
  description = "Subnet ID for the AKS cluster"
  type        = string
}

variable "availability_zones" {
  description = "Availability zones for the node pool"
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "default_node_labels" {
  description = "Additional labels to apply to system nodes"
  type        = map(string)
  default     = {}
}

variable "service_cidr" {
  description = "CIDR range for Kubernetes services"
  type        = string
  default     = "10.0.0.0/16"
}

variable "dns_service_ip" {
  description = "DNS service IP (must be within service_cidr)"
  type        = string
  default     = "10.0.0.10"
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID for diagnostics and OMS agent"
  type        = string
}

variable "key_vault_id" {
  description = "Key Vault ID for secrets provider (empty string to skip)"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
