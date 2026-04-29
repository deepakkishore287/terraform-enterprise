##############################################################################
# bootstrap/main.tf
#
# Run ONCE per project to create:
#   1. Storage account + blob container  → Terraform remote state
#   2. Key Vault                         → All secrets live here; never in code
#
# Usage:
#   cd bootstrap
#   terraform init
#   terraform apply -var-file=bootstrap.tfvars
#   # Capture outputs → update env/*/backend.tf and env/*/terraform.tfvars
##############################################################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
  }
}

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "bootstrap" {
  name     = "${var.project}-bootstrap-rg"
  location = var.location
  tags     = var.tags
}

# ── Unique suffix so storage account names don't collide ─────────────────────
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# ── Remote State: Storage Account ─────────────────────────────────────────────
resource "azurerm_storage_account" "tfstate" {
  name                     = "${var.project}tfstate${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.bootstrap.name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  min_tls_version          = "TLS1_2"

  # Harden: no anonymous blob access
  allow_nested_items_to_be_public = false

  blob_properties {
    versioning_enabled = true # roll back state if corruption occurs
    delete_retention_policy {
      days = 30
    }
  }

  tags = var.tags
}

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_id  = azurerm_storage_account.tfstate.id
  container_access_type = "private"
}

# ── Key Vault ─────────────────────────────────────────────────────────────────
resource "azurerm_key_vault" "kv" {
  name                       = "${var.project}-kv-${random_string.suffix.result}"
  location                   = var.location
  resource_group_name        = azurerm_resource_group.bootstrap.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = true

  # Bootstrap caller gets full secret management; CI/CD SP gets read access.
  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = data.azurerm_client_config.current.object_id
    secret_permissions = ["Get", "Set", "Delete", "List", "Purge", "Recover"]
  }

  # CI/CD service principal — read-only at deploy time
  dynamic "access_policy" {
    for_each = var.cicd_service_principal_object_id != null ? [1] : []
    content {
      tenant_id  = data.azurerm_client_config.current.tenant_id
      object_id  = var.cicd_service_principal_object_id
      secret_permissions = ["Get", "List"]
    }
  }

  tags = var.tags
}

# ── Secrets (set here once; rotate through the portal/CLI, never via code) ───
resource "azurerm_key_vault_secret" "dev_admin_username" {
  name         = "dev-admin-username"
  value        = var.dev_admin_username
  key_vault_id = azurerm_key_vault.kv.id
  content_type = "text/plain"
  tags         = { environment = "dev" }
}

resource "azurerm_key_vault_secret" "dev_admin_password" {
  name         = "dev-admin-password"
  value        = var.dev_admin_password
  key_vault_id = azurerm_key_vault.kv.id
  content_type = "text/plain"
  tags         = { environment = "dev" }
}

resource "azurerm_key_vault_secret" "dev_linux_ssh_public_key" {
  name         = "dev-linux-ssh-public-key"
  value        = var.dev_linux_ssh_public_key
  key_vault_id = azurerm_key_vault.kv.id
  content_type = "text/plain"
  tags         = { environment = "dev" }
}

resource "azurerm_key_vault_secret" "prod_admin_username" {
  name         = "prod-admin-username"
  value        = var.prod_admin_username
  key_vault_id = azurerm_key_vault.kv.id
  content_type = "text/plain"
  tags         = { environment = "prod" }
}

resource "azurerm_key_vault_secret" "prod_admin_password" {
  name         = "prod-admin-password"
  value        = var.prod_admin_password
  key_vault_id = azurerm_key_vault.kv.id
  content_type = "text/plain"
  tags         = { environment = "prod" }
}

resource "azurerm_key_vault_secret" "prod_linux_ssh_public_key" {
  name         = "prod-linux-ssh-public-key"
  value        = var.prod_linux_ssh_public_key
  key_vault_id = azurerm_key_vault.kv.id
  content_type = "text/plain"
  tags         = { environment = "prod" }
}
