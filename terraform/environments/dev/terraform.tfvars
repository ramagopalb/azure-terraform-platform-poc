# =============================================================================
# Dev Environment — Variable Values
# =============================================================================

subscription_id    = "00000000-0000-0000-0000-000000000000"
project_name       = "platform"
environment        = "dev"
location           = "uksouth"
cost_centre        = "platform-engineering"
notification_email = "platform-team@example.com"

# Networking
vnet_address_space = ["10.1.0.0/16"]
aks_subnet_cidr    = "10.1.0.0/20"
appgw_subnet_cidr  = "10.1.16.0/24"

# AKS
kubernetes_version = "1.28"
aks_vm_size        = "Standard_D4s_v5"
aks_min_nodes      = 2
aks_max_nodes      = 5
