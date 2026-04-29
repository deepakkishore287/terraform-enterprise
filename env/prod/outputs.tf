output "resource_group_name" {
  description = "Name of the prod environment resource group"
  value       = azurerm_resource_group.rg.name
}

output "linux_vm_private_ip" {
  description = "Private IP of the Linux VM — connect via Azure Bastion"
  value       = module.linux_vm.private_ip_address
}

output "windows_vm_private_ip" {
  description = "Private IP of the Windows VM — connect via Azure Bastion"
  value       = module.windows_vm.private_ip_address
}

output "linux_vm_identity_principal_id" {
  description = "Managed identity principal ID for the Linux VM"
  value       = module.linux_vm.system_assigned_identity_principal_id
}

output "windows_vm_identity_principal_id" {
  description = "Managed identity principal ID for the Windows VM"
  value       = module.windows_vm.system_assigned_identity_principal_id
}

output "bastion_id" {
  description = "Resource ID of Azure Bastion"
  value       = module.network.bastion_id
}

output "vnet_id" {
  description = "Resource ID of the prod VNet"
  value       = module.network.vnet_id
}
