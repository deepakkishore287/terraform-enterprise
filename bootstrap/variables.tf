variable "project" {
  description = "Short project name used as a prefix for all resources (lowercase, no spaces)"
  type        = string
  default     = "myapp"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,8}$", var.project))
    error_message = "project must be lowercase alphanumeric, 2-9 chars, start with a letter."
  }
}

variable "location" {
  description = "Azure region for bootstrap resources"
  type        = string
  default     = "Central India"
}

variable "tags" {
  description = "Tags applied to all bootstrap resources"
  type        = map(string)
  default = {
    managed_by  = "terraform"
    environment = "shared"
  }
}

variable "cicd_service_principal_object_id" {
  description = "Object ID of the CI/CD service principal (granted read-only KV access). Leave null to skip."
  type        = string
  default     = null
  sensitive   = true
}

# ── Dev secrets ───────────────────────────────────────────────────────────────
variable "dev_admin_username" {
  description = "Dev VM administrator username"
  type        = string
  sensitive   = true
}

variable "dev_admin_password" {
  description = "Dev VM administrator password (Windows VM)"
  type        = string
  sensitive   = true
}

variable "dev_linux_ssh_public_key" {
  description = "SSH public key content for dev Linux VM admin user"
  type        = string
  sensitive   = true
}

# ── Prod secrets ──────────────────────────────────────────────────────────────
variable "prod_admin_username" {
  description = "Prod VM administrator username"
  type        = string
  sensitive   = true
}

variable "prod_admin_password" {
  description = "Prod VM administrator password (Windows VM)"
  type        = string
  sensitive   = true
}

variable "prod_linux_ssh_public_key" {
  description = "SSH public key content for prod Linux VM admin user"
  type        = string
  sensitive   = true
}
