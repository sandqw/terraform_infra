data "azurerm_client_config" "current" {}

module "acr" {
  source = "../../../modules/acr"

  name                = var.acr_name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Premium"
  tags                = local.common_tags
}

module "keyvault" {
  source = "../../../modules/keyvault"

  name                = var.keyvault_name
  resource_group_name = var.resource_group_name
  location            = var.location
  tenant_id           = data.azurerm_client_config.current.tenant_id
  tags                = local.common_tags
}
