##############################################################################
# modules/linux_vm/main.tf
#
# Changes from original:
#   ✓  Optional azurerm_public_ip — controlled by var.enable_public_ip
#   ✗  No password auth      — SSH key only (key comes from Key Vault)
#   ✓  System-assigned managed identity (lets the VM call Azure APIs)
#   ✓  Parameterised VM size and disk tier for dev/prod flexibility
#   ✓  Named OS disk for cleaner resource management
##############################################################################

resource "azurerm_public_ip" "pip" {
  count = var.enable_public_ip ? 1 : 0

  name                = "${var.vm_name}-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = var.tags
}

resource "azurerm_network_interface" "nic" {
  name                = var.nic_name
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.enable_public_ip ? azurerm_public_ip.pip[0].id : null
  }

  tags = var.tags
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                = var.vm_name
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = var.vm_size

  admin_username                  = var.admin_username
  disable_password_authentication = true # enforce key-only auth

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key # sourced from Key Vault in the env layer
  }

  network_interface_ids = [azurerm_network_interface.nic.id]

  # Managed identity so this VM can authenticate to Azure services (Key Vault, etc.)
  identity {
    type = "SystemAssigned"
  }

  os_disk {
    name                 = "${var.vm_name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = var.os_disk_type
    disk_size_gb         = var.os_disk_size_gb
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  custom_data = var.custom_data != null ? base64encode(var.custom_data) : null

  tags = var.tags
}
