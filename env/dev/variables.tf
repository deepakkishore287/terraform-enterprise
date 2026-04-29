variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "Central India"
}

variable "project" {
  description = "Short project name used in resource naming"
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Environment name — must match Key Vault secret prefixes"
  type        = string
  default     = "dev"
}

variable "key_vault_name" {
  description = "Name of the Key Vault created by bootstrap — no default, must be explicit"
  type        = string
}

variable "key_vault_resource_group" {
  description = "Resource group containing the Key Vault"
  type        = string
}

variable "vm_size" {
  description = "Azure VM SKU applied to both VMs in this environment"
  type        = string
  default     = "Standard_D2s_v3" # cost-optimised for dev
}

variable "tags" {
  description = "Tags applied to every resource in this environment"
  type        = map(string)
  default     = {}
}

variable "allowed_ssh_ips" {
  description = "List of public IPs (CIDR) allowed to SSH into VMs"
  type        = list(string)
  default     = []
}

variable "allowed_rdp_ips" {
  description = "List of public IPs (CIDR) allowed to RDP into VMs"
  type        = list(string)
  default     = []
}

variable "allowed_dev_ips" {
  description = "List of public IPs (CIDR) allowed to RDP into VMs"
  type        = list(string)
  default     = []
}
