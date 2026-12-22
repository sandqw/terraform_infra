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
