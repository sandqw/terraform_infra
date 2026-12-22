resource "azurerm_resource_group" "state" {
  name     = "rg-terraform-state"
  location = var.location

  tags = {
    environment = "management"
    managed_by  = "terraform"
    purpose     = "terraform-state"
  }
}

resource "azurerm_storage_account" "state" {
  name                     = "stateaksprod2026"
  resource_group_name      = azurerm_resource_group.state.name
  location                 = azurerm_resource_group.state.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = true

  blob_properties {
    versioning_enabled = true
  }

  tags = {
    environment = "management"
    managed_by  = "terraform"
    purpose     = "terraform-state"
  }
}

resource "azurerm_storage_container" "state" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
}
