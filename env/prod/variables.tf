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
  default     = "prod"
}

variable "key_vault_name" {
  description = "Name of the Key Vault created by bootstrap"
  type        = string
}

variable "key_vault_resource_group" {
  description = "Resource group containing the Key Vault"
  type        = string
}

variable "vm_size" {
  description = "Azure VM SKU applied to both VMs in this environment"
  type        = string
  default     = "Standard_D2s_v3" 
}

variable "tags" {
  description = "Tags applied to every resource in this environment"
  type        = map(string)
  default     = {}
}
