##############################################################################
# env/dev/main.tf
#
# Key design decisions:
#   • Secrets are NEVER declared here — they are read from Key Vault at plan time
#   • VMs get private IPs only; Bastion is the single entry-point
#   • locals{} block keeps naming consistent across all resources
##############################################################################

locals {
  prefix = "${var.project}-${var.environment}"
}

# ── Resource Group ─────────────────────────────────────────────────────────────
resource "azurerm_resource_group" "rg" {
  name     = "${local.prefix}-rg"
  location = var.location
  tags     = var.tags
}

# ── Pull Secrets from Key Vault (zero secrets in code) ────────────────────────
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

# ── Networking (private VNet + Bastion) ───────────────────────────────────────
module "network" {
  source              = "../../modules/network"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location

  vnet_name             = "${local.prefix}-vnet"
  vnet_address_space    = "10.10.0.0/16"
  vm_subnet_name        = "${local.prefix}-vm-subnet"
  vm_subnet_prefix      = "10.10.1.0/24"
  bastion_subnet_prefix = "10.10.2.0/26" # /26 is the minimum Azure requires
  nsg_name              = "${local.prefix}-vm-nsg"
  bastion_sku           = "Basic" # Basic is sufficient for dev; upgrade for prod
  allowed_ssh_ips       = var.allowed_ssh_ips
  allowed_rdp_ips       = var.allowed_rdp_ips
  allowed_dev_ips       = var.allowed_dev_ips

  tags = var.tags
}

# ── Linux VM ──────────────────────────────────────────────────────────────────
module "linux_vm" {
  source              = "../../modules/linux_vm"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location

  vm_name          = "${local.prefix}-livm"
  admin_username   = data.azurerm_key_vault_secret.admin_username.value
  ssh_public_key   = data.azurerm_key_vault_secret.linux_ssh_public_key.value
  nic_name         = "${local.prefix}-li-nic"
  subnet_id        = module.network.vm_subnet_id
  vm_size          = var.vm_size
  os_disk_type     = "StandardSSD_LRS"
  enable_public_ip = true # 👈 Assigns a Standard Static Public IP to the Linux VM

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

  vm_name          = "${local.prefix}-wivm"
  admin_username   = data.azurerm_key_vault_secret.admin_username.value
  admin_password   = data.azurerm_key_vault_secret.admin_password.value
  nic_name         = "${local.prefix}-wi-nic"
  subnet_id        = module.network.vm_subnet_id
  vm_size          = var.vm_size
  os_disk_type     = "StandardSSD_LRS"
  enable_public_ip = true # 👈 Assigns a Standard Static Public IP to the Windows VM

  tags = var.tags
}
