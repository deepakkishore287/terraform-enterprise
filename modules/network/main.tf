##############################################################################
# modules/network/main.tf
#
# Creates:
#   • Virtual Network with parameterized address space
#   • VM subnet (all VMs land here — no public IPs)
#   • AzureBastionSubnet (fixed name required by Azure)
#   • NSG that blocks all internet inbound; SSH/RDP only from VirtualNetwork
#   • Azure Bastion host (the ONLY path to reach VMs from outside)
##############################################################################

# ── Virtual Network ───────────────────────────────────────────────────────────
resource "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = [var.vnet_address_space]
  tags                = var.tags
}

# ── VM Subnet ─────────────────────────────────────────────────────────────────
resource "azurerm_subnet" "vm" {
  name                 = var.vm_subnet_name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.vm_subnet_prefix]
}

# ── Bastion Subnet (Azure enforces this exact name) ───────────────────────────
resource "azurerm_subnet" "bastion" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.bastion_subnet_prefix] # must be at least /26
}

# ── NSG: zero internet exposure ───────────────────────────────────────────────
resource "azurerm_network_security_group" "vm" {
  name                = var.nsg_name
  location            = var.location
  resource_group_name = var.resource_group_name

  # SSH — only reachable via Bastion (which is inside VirtualNetwork)
  security_rule {
    name                       = "Allow-SSH-VNet"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }

  # RDP — same: only from Bastion inside the VNet
  security_rule {
    name                       = "Allow-RDP-VNet"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }

  # App port — internal traffic only
  security_rule {
    name                       = "Allow-App-VNet"
    priority                   = 1002
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3000"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }


  # SSH — allowed from specific public IPs (only created if list is non-empty)
  dynamic "security_rule" {
    for_each = length(var.allowed_ssh_ips) > 0 ? [1] : []
    content {
      name                       = "Allow-SSH-PublicIPs"
      priority                   = 900
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefixes    = var.allowed_ssh_ips
      destination_address_prefix = "*"
    }
  }

  # RDP — allowed from specific public IPs (only created if list is non-empty)
  dynamic "security_rule" {
    for_each = length(var.allowed_rdp_ips) > 0 ? [1] : []
    content {
      name                       = "Allow-RDP-PublicIPs"
      priority                   = 901
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "3389"
      source_address_prefixes    = var.allowed_rdp_ips
      destination_address_prefix = "*"
    }
  }

  # Dev app port — allowed from specific public IPs
  dynamic "security_rule" {
    for_each = length(var.allowed_dev_ips) > 0 ? [1] : []
    content {
      name                       = "Allow-Dev-App-PublicIPs"
      priority                   = 902
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "8080"
      source_address_prefixes    = var.allowed_dev_ips
      destination_address_prefix = "*"
    }
  }

    # ── Hard deny all other internet inbound ─────────────────────────────────
  security_rule {
    name                       = "Deny-Internet-All"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  tags = var.tags
}

# Associate NSG at the subnet level (applies to all NICs in the subnet)
resource "azurerm_subnet_network_security_group_association" "vm" {
  subnet_id                 = azurerm_subnet.vm.id
  network_security_group_id = azurerm_network_security_group.vm.id
}

# ── Azure Bastion ─────────────────────────────────────────────────────────────
# The ONE public entry-point: browser-based SSH/RDP, no open ports on VMs
resource "azurerm_public_ip" "bastion" {
  name                = "${var.vnet_name}-bastion-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_bastion_host" "bastion" {
  name                = "${var.vnet_name}-bastion"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.bastion_sku

  ip_configuration {
    name                 = "configuration"
    subnet_id            = azurerm_subnet.bastion.id
    public_ip_address_id = azurerm_public_ip.bastion.id
  }

  tags = var.tags
}
