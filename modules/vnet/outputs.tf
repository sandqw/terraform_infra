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
