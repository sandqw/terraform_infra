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
