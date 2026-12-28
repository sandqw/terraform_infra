output "acr_id" {
  value = module.acr.id
}

output "acr_login_server" {
  value = module.acr.login_server
}

output "keyvault_id" {
  value = module.keyvault.id
}

output "keyvault_uri" {
  value = module.keyvault.vault_uri
}
