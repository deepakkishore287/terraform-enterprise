output "vm_id" {
  description = "Resource ID of the Windows VM"
  value       = azurerm_windows_virtual_machine.vm.id
}

output "private_ip_address" {
  description = "Private IP address of the Windows VM"
  value       = azurerm_network_interface.nic.private_ip_address
}

output "public_ip_address" {
  description = "Public IP address of the Windows VM (empty string if enable_public_ip = false)"
  value       = var.enable_public_ip ? azurerm_public_ip.pip[0].ip_address : ""
}

output "system_assigned_identity_principal_id" {
  description = "Principal ID of the system-assigned managed identity (use for RBAC assignments)"
  value       = azurerm_windows_virtual_machine.vm.identity[0].principal_id
}
