###############################################################################
# Dev Environment — Composes all platform modules
###############################################################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }

  backend "azurerm" {
    resource_group_name  = "tfstate-rg"
    storage_account_name = "tfstateplatformdev"
    container_name       = "tfstate"
    key                  = "dev.terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

# ---------------------------------------------------------------------------
# Resource Group
# ---------------------------------------------------------------------------
resource "azurerm_resource_group" "this" {
  name     = "${var.project_name}-${var.environment}-rg"
  location = var.location
  tags     = local.common_tags
}

# ---------------------------------------------------------------------------
# Locals
# ---------------------------------------------------------------------------
locals {
  common_tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
    CostCentre  = var.cost_centre
  }
}

# ---------------------------------------------------------------------------
# Monitoring Module (deployed first — workspace needed by AKS)
# ---------------------------------------------------------------------------
module "monitoring" {
  source = "../../modules/monitoring"

  workspace_name     = "${var.project_name}-${var.environment}-law"
  location           = var.location
  resource_group_name = azurerm_resource_group.this.name
  retention_days     = 30
  notification_email = var.notification_email
  aks_cluster_id     = module.aks.cluster_id

  tags = local.common_tags
}

# ---------------------------------------------------------------------------
# Networking Module
# ---------------------------------------------------------------------------
module "networking" {
  source = "../../modules/networking"

  vnet_name           = "${var.project_name}-${var.environment}-vnet"
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  vnet_address_space  = var.vnet_address_space
  aks_subnet_cidr     = var.aks_subnet_cidr
  appgw_subnet_cidr   = var.appgw_subnet_cidr

  tags = local.common_tags
}

# ---------------------------------------------------------------------------
# AKS Module
# ---------------------------------------------------------------------------
module "aks" {
  source = "../../modules/aks"

  cluster_name               = "${var.project_name}-${var.environment}-aks"
  location                   = var.location
  resource_group_name        = azurerm_resource_group.this.name
  dns_prefix                 = "${var.project_name}-${var.environment}"
  kubernetes_version         = var.kubernetes_version
  system_node_vm_size        = var.aks_vm_size
  system_node_min_count      = var.aks_min_nodes
  system_node_max_count      = var.aks_max_nodes
  aks_subnet_id              = module.networking.aks_subnet_id
  log_analytics_workspace_id = module.monitoring.workspace_id

  tags = local.common_tags
}
