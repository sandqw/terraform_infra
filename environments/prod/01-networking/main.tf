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



module "subnets" {
  for_each = local.subnets

  source = "../../../modules/subnet"

  name                 = each.value.name
  resource_group_name  = module.resource_group.name
  virtual_network_name = module.vnet.name
  address_prefixes     = each.value.address_prefixes
}

module "nsg" {
  for_each = local.network_security_groups

  source = "../../../modules/nsg"

  name                = each.value.name
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  tags                = local.common_tags
}

resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = local.network_security_groups

  subnet_id = module.subnets[each.value.subnet_key].id

  network_security_group_id = module.nsg[each.key].id
}
