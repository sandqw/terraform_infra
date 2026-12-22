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


output "subnet_ids" {
  description = "Map of subnet names to Azure resource IDs"
  value = {
    for key, subnet in module.subnets :
    key => subnet.id
  }
}

output "subnet_address_prefixes" {
  description = "Map of subnet keys to their CIDR ranges"
  value = {
    for key, subnet in module.subnets :
    key => subnet.address_prefixes
  }
}

output "nsg_ids" {
  description = "Network Security Group IDs"

  value = {
    for key, nsg in module.nsg :
    key => nsg.id
  }
}
