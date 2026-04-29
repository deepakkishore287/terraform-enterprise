output "vnet_id" {
  description = "Resource ID of the virtual network"
  value       = azurerm_virtual_network.vnet.id
}

output "vm_subnet_id" {
  description = "Resource ID of the VM subnet"
  value       = azurerm_subnet.vm.id
}

output "nsg_id" {
  description = "Resource ID of the VM network security group"
  value       = azurerm_network_security_group.vm.id
}

output "bastion_id" {
  description = "Resource ID of the Azure Bastion host"
  value       = azurerm_bastion_host.bastion.id
}

output "bastion_public_ip" {
  description = "Public IP address of the Azure Bastion host (used by browser-based access)"
  value       = azurerm_public_ip.bastion.ip_address
}
