variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for all network resources"
  type        = string
}

variable "vnet_name" {
  description = "Name of the virtual network"
  type        = string
}

variable "vnet_address_space" {
  description = "CIDR block for the VNet (e.g. 10.10.0.0/16)"
  type        = string
}

variable "vm_subnet_name" {
  description = "Name of the subnet where VMs will be placed"
  type        = string
}

variable "vm_subnet_prefix" {
  description = "CIDR prefix for the VM subnet (e.g. 10.10.1.0/24)"
  type        = string
}

variable "bastion_subnet_prefix" {
  description = "CIDR prefix for AzureBastionSubnet — must be /26 or larger"
  type        = string

  validation {
    # Ensure the mask is /26 or smaller number (larger subnet)
    condition     = tonumber(split("/", var.bastion_subnet_prefix)[1]) <= 26
    error_message = "bastion_subnet_prefix must be /26 or larger (e.g. /26, /25, /24)."
  }
}

variable "nsg_name" {
  description = "Name of the NSG associated with the VM subnet"
  type        = string
}

variable "bastion_sku" {
  description = "Azure Bastion SKU: Basic (SSH/RDP only) or Standard (extra features)"
  type        = string
  default     = "Basic"

  validation {
    condition     = contains(["Basic", "Standard"], var.bastion_sku)
    error_message = "bastion_sku must be Basic or Standard."
  }
}

variable "tags" {
  description = "Tags applied to all resources in this module"
  type        = map(string)
  default     = {}
}

variable "allowed_ssh_ips" {
  description = "List of public IPs (CIDR) allowed to SSH into VMs from internet. e.g. [\"203.0.113.10/32\"]"
  type        = list(string)
  default     = []
}

variable "allowed_rdp_ips" {
  description = "List of public IPs (CIDR) allowed to RDP into VMs from internet. e.g. [\"203.0.113.10/32\"]"
  type        = list(string)
  default     = []
}

variable "allowed_dev_ips" {
  description = "List of IPs allowed to access the dev app (port 8080)"
  type        = list(string)
  default     = []
}
