
# ==========================================================
# RESOURCE GROUP OUTPUTS
# ==========================================================

output "resource_group_name" {
  description = "Production resource group name"
  value       = data.azurerm_resource_group.existing.name
}

output "resource_group_id" {
  description = "Production resource group resource ID"
  value       = data.azurerm_resource_group.existing.id
}

output "resource_group_location" {
  description = "Azure resource group location"
  value       = data.azurerm_resource_group.existing.location
}


# ==========================================================
# VIRTUAL NETWORK OUTPUTS
# ==========================================================

output "vnet_name" {
  description = "Production virtual network name"
  value       = data.azurerm_virtual_network.existing.name
}

output "vnet_id" {
  description = "Production virtual network resource ID"
  value       = data.azurerm_virtual_network.existing.id
}


# ==========================================================
# ACR OUTPUTS
# ==========================================================

output "acr_name" {
  description = "Azure Container Registry name"
  value       = data.azurerm_container_registry.existing.name
}

output "acr_login_server" {
  description = "Azure Container Registry login server"
  value       = data.azurerm_container_registry.existing.login_server
}


# ==========================================================
# ACR PRIVATE ENDPOINT OUTPUTS
# ==========================================================

output "acr_private_endpoint_name" {
  description = "ACR private endpoint name"
  value       = azurerm_private_endpoint.acr.name
}

output "acr_private_endpoint_id" {
  description = "ACR private endpoint resource ID"
  value       = azurerm_private_endpoint.acr.id
}

output "acr_private_endpoint_ip" {
  description = "ACR private endpoint private IP address"
  value       = azurerm_private_endpoint.acr.private_service_connection[0].private_ip_address
}


# ==========================================================
# KEY VAULT OUTPUTS
# ==========================================================

output "keyvault_name" {
  description = "Azure Key Vault name"
  value       = data.azurerm_key_vault.existing.name
}

output "keyvault_uri" {
  description = "Azure Key Vault URI"
  value       = data.azurerm_key_vault.existing.vault_uri
}


# ==========================================================
# KEY VAULT PRIVATE ENDPOINT OUTPUTS
# ==========================================================

output "keyvault_private_endpoint_name" {
  description = "Key Vault private endpoint name"
  value       = azurerm_private_endpoint.keyvault.name
}

output "keyvault_private_endpoint_id" {
  description = "Key Vault private endpoint resource ID"
  value       = azurerm_private_endpoint.keyvault.id
}

output "keyvault_private_endpoint_ip" {
  description = "Key Vault private endpoint private IP address"
  value       = azurerm_private_endpoint.keyvault.private_service_connection[0].private_ip_address
}


# ==========================================================
# ACR PRIVATE DNS OUTPUTS
# ==========================================================

output "acr_private_dns_zone_name" {
  description = "ACR private DNS zone name"
  value       = azurerm_private_dns_zone.acr.name
}

output "acr_private_dns_zone_id" {
  description = "ACR private DNS zone resource ID"
  value       = azurerm_private_dns_zone.acr.id
}


# ==========================================================
# KEY VAULT PRIVATE DNS OUTPUTS
# ==========================================================

output "keyvault_private_dns_zone_name" {
  description = "Key Vault private DNS zone name"
  value       = azurerm_private_dns_zone.keyvault.name
}

output "keyvault_private_dns_zone_id" {
  description = "Key Vault private DNS zone resource ID"
  value       = azurerm_private_dns_zone.keyvault.id
}


# ==========================================================
# ACR DNS VNET LINK OUTPUTS
# ==========================================================

output "acr_dns_vnet_link_name" {
  description = "ACR DNS virtual network link name"
  value       = azurerm_private_dns_zone_virtual_network_link.acr.name
}

output "acr_dns_vnet_link_id" {
  description = "ACR DNS virtual network link resource ID"
  value       = azurerm_private_dns_zone_virtual_network_link.acr.id
}


# ==========================================================
# KEY VAULT DNS VNET LINK OUTPUTS
# ==========================================================

output "keyvault_dns_vnet_link_name" {
  description = "Key Vault DNS virtual network link name"
  value       = azurerm_private_dns_zone_virtual_network_link.keyvault.name
}

output "keyvault_dns_vnet_link_id" {
  description = "Key Vault DNS virtual network link resource ID"
  value       = azurerm_private_dns_zone_virtual_network_link.keyvault.id
}

