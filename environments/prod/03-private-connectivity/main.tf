# ==========================================================
# EXISTING RESOURCE LOOKUPS
# ==========================================================

data "azurerm_resource_group" "existing" {
  name = var.resource_group_name
}

data "azurerm_virtual_network" "existing" {
  name                = var.vnet_name
  resource_group_name = var.resource_group_name
}

data "azurerm_subnet" "private_endpoints" {
  name                 = var.private_endpoint_subnet_name
  virtual_network_name = data.azurerm_virtual_network.existing.name
  resource_group_name  = var.resource_group_name
}

data "azurerm_container_registry" "existing" {
  name                = var.acr_name
  resource_group_name = var.resource_group_name
}

data "azurerm_key_vault" "existing" {
  name                = var.keyvault_name
  resource_group_name = var.resource_group_name
}


# ==========================================================
# PRIVATE DNS ZONE - ACR
# ==========================================================

resource "azurerm_private_dns_zone" "acr" {
  name                = "privatelink.azurecr.io"
  resource_group_name = data.azurerm_resource_group.existing.name

  tags = var.tags
}


# ==========================================================
# PRIVATE DNS ZONE - KEY VAULT
# ==========================================================

resource "azurerm_private_dns_zone" "keyvault" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = data.azurerm_resource_group.existing.name

  tags = var.tags
}


# ==========================================================
# PRIVATE DNS VNET LINK - ACR
# ==========================================================

resource "azurerm_private_dns_zone_virtual_network_link" "acr" {
  name                  = "link-acr-prod-vnet"
  resource_group_name   = data.azurerm_resource_group.existing.name
  private_dns_zone_name = azurerm_private_dns_zone.acr.name
  virtual_network_id    = data.azurerm_virtual_network.existing.id
  registration_enabled  = false

  tags = var.tags
}


# ==========================================================
# PRIVATE DNS VNET LINK - KEY VAULT
# ==========================================================

resource "azurerm_private_dns_zone_virtual_network_link" "keyvault" {
  name                  = "link-keyvault-prod-vnet"
  resource_group_name   = data.azurerm_resource_group.existing.name
  private_dns_zone_name = azurerm_private_dns_zone.keyvault.name
  virtual_network_id    = data.azurerm_virtual_network.existing.id
  registration_enabled  = false

  tags = var.tags
}


# ==========================================================
# ACR PRIVATE ENDPOINT
# ==========================================================

resource "azurerm_private_endpoint" "acr" {
  name                = "pe-acr-aks-prod-ci"
  location            = data.azurerm_resource_group.existing.location
  resource_group_name = data.azurerm_resource_group.existing.name
  subnet_id           = data.azurerm_subnet.private_endpoints.id

  private_service_connection {
    name                           = "psc-acr-aks-prod-ci"
    private_connection_resource_id = data.azurerm_container_registry.existing.id
    subresource_names              = ["registry"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "dns-zone-group-acr"
    private_dns_zone_ids = [
      azurerm_private_dns_zone.acr.id
    ]
  }

  lifecycle {
    precondition {
      condition     = data.azurerm_container_registry.existing.sku == "Premium"
      error_message = "ACR Private Endpoint requires the existing ACR to use the Premium SKU. Upgrade the ACR separately before proceeding."
    }
  }

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.acr
  ]

  tags = var.tags
}


# ==========================================================
# KEY VAULT PRIVATE ENDPOINT
# ==========================================================

resource "azurerm_private_endpoint" "keyvault" {
  name                = "pe-kv-aks-prod-ci"
  location            = data.azurerm_resource_group.existing.location
  resource_group_name = data.azurerm_resource_group.existing.name
  subnet_id           = data.azurerm_subnet.private_endpoints.id

  private_service_connection {
    name                           = "psc-kv-aks-prod-ci"
    private_connection_resource_id = data.azurerm_key_vault.existing.id
    subresource_names              = ["vault"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "dns-zone-group-keyvault"

    private_dns_zone_ids = [
      azurerm_private_dns_zone.keyvault.id
    ]
  }

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.keyvault
  ]

  tags = var.tags
}
