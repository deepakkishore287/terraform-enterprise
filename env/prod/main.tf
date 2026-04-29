##############################################################################
# env/prod/main.tf
#
# Prod differences vs dev:
#   • Standard Bastion SKU (tunnelling, file copy, shareable links)
#   • Larger default VM size (Standard_D4s_v3)
#   • Premium_LRS OS disks for better IOPS
#   • Non-overlapping VNet CIDR (10.20.0.0/16) to allow future VNet peering
##############################################################################

locals {
  prefix = "${var.project}-${var.environment}"
}

resource "azurerm_resource_group" "rg" {
  name     = "${local.prefix}-rg"
  location = var.location
  tags     = var.tags
}

# ── Pull Secrets from Key Vault ────────────────────────────────────────────────
data "azurerm_key_vault" "kv" {
  name                = var.key_vault_name
  resource_group_name = var.key_vault_resource_group
}

data "azurerm_key_vault_secret" "admin_username" {
  name         = "${var.environment}-admin-username"
  key_vault_id = data.azurerm_key_vault.kv.id
}

data "azurerm_key_vault_secret" "admin_password" {
  name         = "${var.environment}-admin-password"
  key_vault_id = data.azurerm_key_vault.kv.id
}

data "azurerm_key_vault_secret" "linux_ssh_public_key" {
  name         = "${var.environment}-linux-ssh-public-key"
  key_vault_id = data.azurerm_key_vault.kv.id
}

# ── Networking ─────────────────────────────────────────────────────────────────
module "network" {
  source              = "../../modules/network"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location

  vnet_name             = "${local.prefix}-vnet"
  vnet_address_space    = "10.20.0.0/16" # non-overlapping with dev (10.10.x)
  vm_subnet_name        = "${local.prefix}-vm-subnet"
  vm_subnet_prefix      = "10.20.1.0/24"
  bastion_subnet_prefix = "10.20.2.0/26"
  nsg_name              = "${local.prefix}-vm-nsg"
  bastion_sku           = "Standard" # Standard SKU for prod: tunnelling + audit logs

  tags = var.tags
}

# ── Linux VM ──────────────────────────────────────────────────────────────────
module "linux_vm" {
  source              = "../../modules/linux_vm"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location

  vm_name        = "${local.prefix}-linux-vm"
  admin_username = data.azurerm_key_vault_secret.admin_username.value
  ssh_public_key = data.azurerm_key_vault_secret.linux_ssh_public_key.value
  nic_name       = "${local.prefix}-linux-nic"
  subnet_id      = module.network.vm_subnet_id
  vm_size        = var.vm_size
  os_disk_type   = "Premium_LRS" # Premium SSD for prod IOPS

  custom_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y nodejs npm git
  EOF

  tags = var.tags
}

# ── Windows VM ────────────────────────────────────────────────────────────────
module "windows_vm" {
  source              = "../../modules/windows_vm"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location

  vm_name        = "${local.prefix}-win-vm"
  admin_username = data.azurerm_key_vault_secret.admin_username.value
  admin_password = data.azurerm_key_vault_secret.admin_password.value
  nic_name       = "${local.prefix}-win-nic"
  subnet_id      = module.network.vm_subnet_id
  vm_size        = var.vm_size
  os_disk_type   = "Premium_LRS"

  tags = var.tags
}
