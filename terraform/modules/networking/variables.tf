###############################################################################
# Networking Module — Input Variables
###############################################################################

variable "vnet_name" {
  description = "Name of the Virtual Network"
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

variable "vnet_address_space" {
  description = "Address space for the VNet"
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

variable "private_endpoint_subnet_cidr" {
  description = "CIDR for private endpoints subnet"
  type        = string
  default     = "10.1.17.0/24"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
