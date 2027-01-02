variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "Existing production resource group"
  type        = string
  default     = "rg-aks-prod-centralindia"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "Central India"
}

variable "vnet_name" {
  description = "Existing virtual network"
  type        = string
  default     = "vnet-aks-prod"
}

variable "private_endpoint_subnet_name" {
  description = "Existing private endpoint subnet"
  type        = string
  default     = "snet-private-endpoints"
}

variable "acr_name" {
  description = "Existing Azure Container Registry"
  type        = string
  default     = "acraksprodci2026xyz"
}

variable "keyvault_name" {
  description = "Existing Azure Key Vault"
  type        = string
  default     = "kv-aks-prod-ci-2026xyz"
}

variable "tags" {
  description = "Tags for private connectivity resources"
  type        = map(string)

  default = {
    Environment = "Production"
    ManagedBy   = "Terraform"
    Project     = "AKS-Infrastructure"
  }
}
