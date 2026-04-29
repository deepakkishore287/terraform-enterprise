output "resource_group_name" {
  description = "Name of the dev environment resource group"
  value       = azurerm_resource_group.rg.name
}

output "linux_vm_private_ip" {
  description = "Private IP of the Linux VM"
  value       = module.linux_vm.private_ip_address
}

output "linux_vm_public_ip" {
  description = "Public IP of the Linux VM (available after apply)"
  value       = module.linux_vm.public_ip_address
}

output "windows_vm_private_ip" {
  description = "Private IP of the Windows VM"
  value       = module.windows_vm.private_ip_address
}

output "windows_vm_public_ip" {
  description = "Public IP of the Windows VM (available after apply)"
  value       = module.windows_vm.public_ip_address
}

output "linux_vm_identity_principal_id" {
  description = "Managed identity principal ID for the Linux VM (use for RBAC)"
  value       = module.linux_vm.system_assigned_identity_principal_id
}

output "windows_vm_identity_principal_id" {
  description = "Managed identity principal ID for the Windows VM (use for RBAC)"
  value       = module.windows_vm.system_assigned_identity_principal_id
}

output "bastion_id" {
  description = "Resource ID of Azure Bastion — use Azure Portal to connect to VMs"
  value       = module.network.bastion_id
}

output "vnet_id" {
  description = "Resource ID of the VNet (useful for VNet peering)"
  value       = module.network.vnet_id
}
