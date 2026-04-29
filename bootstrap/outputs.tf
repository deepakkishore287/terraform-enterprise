output "storage_account_name" {
  description = "Storage account name for Terraform remote state — copy to env/*/backend.tf"
  value       = azurerm_storage_account.tfstate.name
}

output "storage_container_name" {
  description = "Blob container name for state files"
  value       = azurerm_storage_container.tfstate.name
}

output "bootstrap_resource_group_name" {
  description = "Resource group holding shared infra"
  value       = azurerm_resource_group.bootstrap.name
}

output "key_vault_name" {
  description = "Key Vault name — copy to env/*/terraform.tfvars as key_vault_name"
  value       = azurerm_key_vault.kv.name
}

output "key_vault_id" {
  description = "Resource ID of the Key Vault"
  value       = azurerm_key_vault.kv.id
}

output "key_vault_uri" {
  description = "URI of the Key Vault"
  value       = azurerm_key_vault.kv.vault_uri
}
