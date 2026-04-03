###############################################################################
# Dev Environment — Variables
###############################################################################

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "project_name" {
  description = "Project name used as prefix for all resources"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "cost_centre" {
  description = "Cost centre tag for billing"
  type        = string
  default     = "platform-engineering"
}

variable "notification_email" {
  description = "Email for alert notifications"
  type        = string
}

# Networking
variable "vnet_address_space" {
  description = "VNet address space"
  type        = list(string)
  default     = ["10.1.0.0/16"]
}

variable "aks_subnet_cidr" {
  description = "CIDR for the AKS subnet"
  type        = string
  default     = "10.1.0.0/20"
}

variable "appgw_subnet_cidr" {
  description = "CIDR for the Application Gateway subnet"
  type        = string
  default     = "10.1.16.0/24"
}

# AKS
variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.28"
}

variable "aks_vm_size" {
  description = "VM size for AKS system nodes"
  type        = string
  default     = "Standard_D4s_v5"
}

variable "aks_min_nodes" {
  description = "Minimum AKS system node count"
  type        = number
  default     = 2
}

variable "aks_max_nodes" {
  description = "Maximum AKS system node count"
  type        = number
  default     = 5
}
