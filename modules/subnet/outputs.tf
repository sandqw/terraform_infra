output "id" {
  value       = azurerm_subnet.this.id
  description = "Subnet resource ID"
}

output "name" {
  value       = azurerm_subnet.this.name
  description = "Subnet name"
}


output "address_prefixes" {
  description = "Subnet address prefixes"
  value       = azurerm_subnet.this.address_prefixes
}

