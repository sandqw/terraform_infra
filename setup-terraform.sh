
#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$HOME/azure-aks-enterprise"

echo "Creating Azure AKS Enterprise Terraform project..."

mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

# --------------------------------------------------
# 1. PROJECT DIRECTORY STRUCTURE
# --------------------------------------------------

mkdir -p modules/{resource-group,vnet,subnet,nsg,route-table,firewall,private-endpoint,private-dns,acr,keyvault,storage-account,aks,linux-vm}

mkdir -p environments/prod/{01-networking,02-security,03-private-endpoints,04-acr,05-keyvault,06-storage,07-aks}

# --------------------------------------------------
# 2. RESOURCE GROUP MODULE
# --------------------------------------------------

cat > modules/resource-group/versions.tf <<'EOF'
terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}
EOF

cat > modules/resource-group/variables.tf <<'EOF'
variable "name" {
  description = "Azure Resource Group name"
  type        = string

  validation {
    condition     = length(trimspace(var.name)) >= 1 && length(var.name) <= 90
    error_message = "Resource Group name must contain 1 to 90 characters."
  }
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}
EOF

cat > modules/resource-group/main.tf <<'EOF'
resource "azurerm_resource_group" "this" {
  name     = var.name
  location = var.location
  tags     = var.tags
}
EOF

cat > modules/resource-group/outputs.tf <<'EOF'
output "name" {
  value       = azurerm_resource_group.this.name
  description = "Resource Group name"
}

output "id" {
  value       = azurerm_resource_group.this.id
  description = "Resource Group ID"
}

output "location" {
  value       = azurerm_resource_group.this.location
  description = "Resource Group location"
}
EOF

# --------------------------------------------------
# 3. VNET MODULE
# --------------------------------------------------

cat > modules/vnet/versions.tf <<'EOF'
terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}
EOF

cat > modules/vnet/variables.tf <<'EOF'
variable "name" {
  description = "Virtual Network name"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "address_space" {
  description = "VNet address space"
  type        = list(string)
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = {}
}
EOF

cat > modules/vnet/main.tf <<'EOF'
resource "azurerm_virtual_network" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  tags                = var.tags
}
EOF

cat > modules/vnet/outputs.tf <<'EOF'
output "id" {
  value       = azurerm_virtual_network.this.id
  description = "VNet resource ID"
}

output "name" {
  value       = azurerm_virtual_network.this.name
  description = "VNet name"
}

output "address_space" {
  value       = azurerm_virtual_network.this.address_space
  description = "VNet address space"
}
EOF

# --------------------------------------------------
# 4. SUBNET MODULE
# --------------------------------------------------

cat > modules/subnet/variables.tf <<'EOF'
variable "name" {
  type        = string
  description = "Subnet name"
}

variable "resource_group_name" {
  type        = string
  description = "Resource Group name"
}

variable "virtual_network_name" {
  type        = string
  description = "VNet name"
}

variable "address_prefixes" {
  type        = list(string)
  description = "Subnet CIDR ranges"
}

variable "service_endpoints" {
  type        = list(string)
  default     = []
  description = "Azure service endpoints"
}
EOF

cat > modules/subnet/main.tf <<'EOF'
resource "azurerm_subnet" "this" {
  name                 = var.name
  resource_group_name  = var.resource_group_name
  virtual_network_name = var.virtual_network_name
  address_prefixes     = var.address_prefixes
  service_endpoints    = var.service_endpoints
}
EOF

cat > modules/subnet/outputs.tf <<'EOF'
output "id" {
  value       = azurerm_subnet.this.id
  description = "Subnet resource ID"
}

output "name" {
  value       = azurerm_subnet.this.name
  description = "Subnet name"
}
EOF

# --------------------------------------------------
# 5. NSG MODULE
# --------------------------------------------------

cat > modules/nsg/variables.tf <<'EOF'
variable "name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
EOF

cat > modules/nsg/main.tf <<'EOF'
resource "azurerm_network_security_group" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}
EOF

cat > modules/nsg/outputs.tf <<'EOF'
output "id" {
  value = azurerm_network_security_group.this.id
}
EOF

# --------------------------------------------------
# 6. ROUTE TABLE MODULE
# --------------------------------------------------

cat > modules/route-table/variables.tf <<'EOF'
variable "name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
EOF

cat > modules/route-table/main.tf <<'EOF'
resource "azurerm_route_table" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}
EOF

cat > modules/route-table/outputs.tf <<'EOF'
output "id" {
  value = azurerm_route_table.this.id
}
EOF

# --------------------------------------------------
# 7. PRIVATE DNS MODULE
# --------------------------------------------------

cat > modules/private-dns/variables.tf <<'EOF'
variable "name" {
  type        = string
  description = "Private DNS zone name"
}

variable "resource_group_name" {
  type        = string
  description = "Resource Group name"
}

variable "virtual_network_id" {
  type        = string
  description = "VNet resource ID"
}

variable "registration_enabled" {
  type    = bool
  default = false
}
EOF

cat > modules/private-dns/main.tf <<'EOF'
resource "azurerm_private_dns_zone" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  name                  = "${replace(var.name, ".", "-")}-vnet-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.this.name
  virtual_network_id    = var.virtual_network_id
  registration_enabled = var.registration_enabled
}
EOF

cat > modules/private-dns/outputs.tf <<'EOF'
output "id" {
  value = azurerm_private_dns_zone.this.id
}

output "name" {
  value = azurerm_private_dns_zone.this.name
}
EOF

# --------------------------------------------------
# 8. PRIVATE ENDPOINT MODULE
# --------------------------------------------------

cat > modules/private-endpoint/variables.tf <<'EOF'
variable "name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "private_connection_resource_id" {
  type = string
}

variable "subresource_names" {
  type = list(string)
}

variable "is_manual_connection" {
  type    = bool
  default = false
}
EOF

cat > modules/private-endpoint/main.tf <<'EOF'
resource "azurerm_private_endpoint" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = "${var.name}-connection"
    private_connection_resource_id = var.private_connection_resource_id
    subresource_names              = var.subresource_names
    is_manual_connection           = var.is_manual_connection
  }
}
EOF

cat > modules/private-endpoint/outputs.tf <<'EOF'
output "id" {
  value = azurerm_private_endpoint.this.id
}

output "private_ip_addresses" {
  value = azurerm_private_endpoint.this.private_service_connection
}
EOF

# --------------------------------------------------
# 9. ACR MODULE
# --------------------------------------------------

cat > modules/acr/variables.tf <<'EOF'
variable "name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "sku" {
  type    = string
  default = "Premium"
}

variable "tags" {
  type    = map(string)
  default = {}
}
EOF

cat > modules/acr/main.tf <<'EOF'
resource "azurerm_container_registry" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.sku
  admin_enabled       = false
  tags                = var.tags
}
EOF

cat > modules/acr/outputs.tf <<'EOF'
output "id" {
  value = azurerm_container_registry.this.id
}

output "login_server" {
  value = azurerm_container_registry.this.login_server
}
EOF

# --------------------------------------------------
# 10. KEY VAULT MODULE
# --------------------------------------------------

cat > modules/keyvault/variables.tf <<'EOF'
variable "name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "tenant_id" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
EOF

cat > modules/keyvault/main.tf <<'EOF'
resource "azurerm_key_vault" "this" {
  name                       = var.name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = var.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = true
  tags                       = var.tags
}
EOF

cat > modules/keyvault/outputs.tf <<'EOF'
output "id" {
  value = azurerm_key_vault.this.id
}

output "vault_uri" {
  value = azurerm_key_vault.this.vault_uri
}
EOF

# --------------------------------------------------
# 11. STORAGE ACCOUNT MODULE
# --------------------------------------------------

cat > modules/storage-account/variables.tf <<'EOF'
variable "name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "account_tier" {
  type    = string
  default = "Standard"
}

variable "replication_type" {
  type    = string
  default = "LRS"
}

variable "tags" {
  type    = map(string)
  default = {}
}
EOF

cat > modules/storage-account/main.tf <<'EOF'
resource "azurerm_storage_account" "this" {
  name                     = var.name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.account_tier
  account_replication_type = var.replication_type
  min_tls_version          = "TLS1_2"
  tags                     = var.tags
}
EOF

cat > modules/storage-account/outputs.tf <<'EOF'
output "id" {
  value = azurerm_storage_account.this.id
}

output "name" {
  value = azurerm_storage_account.this.name
}
EOF

# --------------------------------------------------
# 12. LINUX VM MODULE (JUMPBOX)
# --------------------------------------------------

cat > modules/linux-vm/variables.tf <<'EOF'
variable "name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "admin_username" {
  type = string
}

variable "admin_ssh_public_key" {
  type      = string
  sensitive = true
}

variable "vm_size" {
  type    = string
  default = "Standard_B2s"
}

variable "tags" {
  type    = map(string)
  default = {}
}
EOF

cat > modules/linux-vm/main.tf <<'EOF'
resource "azurerm_network_interface" "this" {
  name                = "${var.name}-nic"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = var.vm_size
  admin_username      = var.admin_username
  network_interface_ids = [
    azurerm_network_interface.this.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  disable_password_authentication = true
  tags                            = var.tags
}
EOF

cat > modules/linux-vm/outputs.tf <<'EOF'
output "id" {
  value = azurerm_linux_virtual_machine.this.id
}

output "private_ip_address" {
  value = azurerm_network_interface.this.private_ip_address
}
EOF

# --------------------------------------------------
# 13. AKS MODULE
# --------------------------------------------------

cat > modules/aks/variables.tf <<'EOF'
variable "name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "dns_prefix" {
  type = string
}

variable "node_subnet_id" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
EOF

cat > modules/aks/main.tf <<'EOF'
resource "azurerm_kubernetes_cluster" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.dns_prefix

  private_cluster_enabled = true

  default_node_pool {
    name           = "system"
    node_count     = 1
    vm_size        = "Standard_D2s_v5"
    vnet_subnet_id = var.node_subnet_id
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin = "azure"
    network_policy = "azure"
    outbound_type  = "loadBalancer"
  }

  tags = var.tags
}
EOF

cat > modules/aks/outputs.tf <<'EOF'
output "id" {
  value = azurerm_kubernetes_cluster.this.id
}

output "name" {
  value = azurerm_kubernetes_cluster.this.name
}

output "kube_config" {
  value     = azurerm_kubernetes_cluster.this.kube_config
  sensitive = true
}
EOF

# --------------------------------------------------
# 14. FIREWALL MODULE PLACEHOLDER
# --------------------------------------------------

cat > modules/firewall/README.md <<'EOF'
# Azure Firewall Module

Reserved for a future architecture extension.

Azure Firewall is intentionally not deployed in the initial design.
EOF

# --------------------------------------------------
# 15. ROOT NETWORKING CONFIGURATION
# --------------------------------------------------

cat > environments/prod/01-networking/versions.tf <<'EOF'
terraform {
  required_version = ">= 1.9.0, < 2.0.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
EOF

cat > environments/prod/01-networking/providers.tf <<'EOF'
provider "azurerm" {
  features {}

  subscription_id = var.subscription_id
}
EOF

cat > environments/prod/01-networking/variables.tf <<'EOF'
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "Central India"
}

variable "resource_group_name" {
  description = "Resource Group name"
  type        = string
  default     = "rg-aks-prod-centralindia"
}

variable "vnet_name" {
  description = "Virtual Network name"
  type        = string
  default     = "vnet-aks-prod"
}

variable "vnet_address_space" {
  description = "VNet address space"
  type        = list(string)
  default     = ["10.42.0.0/16"]
}
EOF

cat > environments/prod/01-networking/locals.tf <<'EOF'
locals {
  common_tags = {
    environment = "prod"
    project     = "private-aks-platform"
    managed_by  = "terraform"
    workload    = "aks"
  }
}
EOF

cat > environments/prod/01-networking/main.tf <<'EOF'
module "resource_group" {
  source = "../../../modules/resource-group"

  name     = var.resource_group_name
  location = var.location

  tags = local.common_tags
}

module "vnet" {
  source = "../../../modules/vnet"

  name                = var.vnet_name
  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  address_space       = var.vnet_address_space
  tags                = local.common_tags
}
EOF

cat > environments/prod/01-networking/outputs.tf <<'EOF'
output "resource_group_name" {
  value = module.resource_group.name
}

output "resource_group_id" {
  value = module.resource_group.id
}

output "resource_group_location" {
  value = module.resource_group.location
}

output "vnet_id" {
  value = module.vnet.id
}

output "vnet_name" {
  value = module.vnet.name
}

output "vnet_address_space" {
  value = module.vnet.address_space
}
EOF

cat > environments/prod/01-networking/terraform.tfvars.example <<'EOF'
subscription_id = "YOUR-AZURE-SUBSCRIPTION-ID"
EOF

# --------------------------------------------------
# 16. GITIGNORE
# --------------------------------------------------

cat > .gitignore <<'EOF'
.terraform/
*.tfstate
*.tfstate.*
*.tfplan
terraform.tfvars
*.tfvars
crash.log
crash.*.log
override.tf
override.tf.json
*_override.tf
*_override.tf.json
EOF

# --------------------------------------------------
# 17. PROJECT README
# --------------------------------------------------

cat > README.md <<'EOF'
# Azure Enterprise Private AKS Platform

Region: Central India

VNet: vnet-aks-prod
VNet CIDR: 10.42.0.0/16

Resource Group: rg-aks-prod-centralindia

Architecture:
- Private AKS
- Azure CNI
- Private ACR
- Private Key Vault
- Private Storage
- Private DNS
- Linux management VM
- Terraform IaC
- Azure DevOps OIDC (planned)

IMPORTANT:
The modules are initial scaffolding and require architecture-specific
validation and integration before deployment.

Do not apply unreviewed modules.
EOF

echo
echo "Project files created successfully."
echo "Project directory: $PROJECT_DIR"
echo
echo "Next steps:"
echo "cd $PROJECT_DIR"
echo "find . -maxdepth 4 -type f | sort"
echo "terraform fmt -recursive"

