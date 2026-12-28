terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "stateaksprod2026"
    container_name       = "tfstate"
    key                  = "prod-platform-services.tfstate"
    use_azuread_auth     = true
  }
}
