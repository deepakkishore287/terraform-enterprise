variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "vm_name" {
  description = "Name of the Linux virtual machine"
  type        = string
}

variable "admin_username" {
  description = "Administrator username (fetched from Key Vault by the env layer)"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key content for admin authentication (fetched from Key Vault)"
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
  description = "OS disk size in GB (minimum 30)"
  type        = number
  default     = 64
}

variable "custom_data" {
  description = "Cloud-init script (plain text). Will be base64-encoded before sending to Azure."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to all resources in this module"
  type        = map(string)
  default     = {}
}

variable "enable_public_ip" {
  description = "Set to true to assign a Standard Static Public IP to the VM. Default is false (private only via Bastion)."
  type        = bool
  default     = false
}
