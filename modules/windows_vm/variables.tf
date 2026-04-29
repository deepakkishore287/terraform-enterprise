variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "vm_name" {
  description = "Name of the Windows virtual machine"
  type        = string
}

variable "admin_username" {
  description = "Administrator username (fetched from Key Vault by the env layer)"
  type        = string
}

variable "admin_password" {
  description = "Administrator password (fetched from Key Vault by the env layer)"
  type        = string
  sensitive   = true
}

variable "subnet_id" {
  description = "Resource ID of the subnet to attach the NIC to"
  type        = string
}

variable "nic_name" {
  description = "Name of the network interface resource"
  type        = string
}

variable "vm_size" {
  description = "Azure VM SKU (e.g. Standard_B2s for dev, Standard_D4s_v3 for prod)"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "os_disk_type" {
  description = "Storage type for the OS disk: Standard_LRS | StandardSSD_LRS | Premium_LRS"
  type        = string
  default     = "StandardSSD_LRS"

  validation {
    condition     = contains(["Standard_LRS", "StandardSSD_LRS", "Premium_LRS"], var.os_disk_type)
    error_message = "os_disk_type must be Standard_LRS, StandardSSD_LRS, or Premium_LRS."
  }
}

variable "os_disk_size_gb" {
  description = "OS disk size in GB (minimum 128 for Windows)"
  type        = number
  default     = 128
}

variable "enable_public_ip" {
  description = "Set to true to assign a Standard Static Public IP to the VM. Default is false (private only via Bastion)."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to all resources in this module"
  type        = map(string)
  default     = {}
}
