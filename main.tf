# Resource Group 1 - East Asia
resource "azurerm_resource_group" "giridhar-rg1" {
  name     = var.resource_group_name1
  location = var.location1
}

# Resource Group 2 - Canada Central
resource "azurerm_resource_group" "giridhar-rg2" {
  name     = var.resource_group_name2
  location = var.location2
}

# VNet 1
resource "azurerm_virtual_network" "giri-vnet1" {
  name                = "giri-vnet1"
  address_space       = ["10.5.0.0/16"]
  location            = azurerm_resource_group.giridhar-rg1.location
  resource_group_name = azurerm_resource_group.giridhar-rg1.name
}

# VNet 2
resource "azurerm_virtual_network" "giri-vnet2" {
  name                = "giri-vnet2"
  address_space       = ["10.15.0.0/16"]
  location            = azurerm_resource_group.giridhar-rg2.location
  resource_group_name = azurerm_resource_group.giridhar-rg2.name
}

# Subnet 1
resource "azurerm_subnet" "giri-subnet1" {
  name                 = "giri-subnet1"
  resource_group_name  = azurerm_resource_group.giridhar-rg1.name
  virtual_network_name = azurerm_virtual_network.giri-vnet1.name
  address_prefixes     = ["10.5.1.0/24"]
}

# Subnet 2
resource "azurerm_subnet" "giri-subnet2" {
  name                 = "giri-subnet2"
  resource_group_name  = azurerm_resource_group.giridhar-rg2.name
  virtual_network_name = azurerm_virtual_network.giri-vnet2.name
  address_prefixes     = ["10.15.1.0/24"]
}

# VNet Peering 1 to 2
resource "azurerm_virtual_network_peering" "giri-peer1to2" {
  name                      = "giri-peer1to2"
  resource_group_name       = azurerm_resource_group.giridhar-rg1.name
  virtual_network_name      = azurerm_virtual_network.giri-vnet1.name
  remote_virtual_network_id = azurerm_virtual_network.giri-vnet2.id
}

# VNet Peering 2 to 1
resource "azurerm_virtual_network_peering" "giri-peer2to1" {
  name                      = "giri-peer2to1"
  resource_group_name       = azurerm_resource_group.giridhar-rg2.name
  virtual_network_name      = azurerm_virtual_network.giri-vnet2.name
  remote_virtual_network_id = azurerm_virtual_network.giri-vnet1.id
}

# Public IP for VM1
resource "azurerm_public_ip" "giri-pip1" {
  name                = "giri-pip1"
  location            = azurerm_resource_group.giridhar-rg1.location
  resource_group_name = azurerm_resource_group.giridhar-rg1.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# NIC for VM1 (with public IP)
resource "azurerm_network_interface" "giri-nic1" {
  name                = "giri-nic1"
  location            = azurerm_resource_group.giridhar-rg1.location
  resource_group_name = azurerm_resource_group.giridhar-rg1.name
  ip_configuration {
    name                          = "giri-ipconfig1"
    subnet_id                     = azurerm_subnet.giri-subnet1.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.giri-pip1.id
  }
}

# NIC for VM2 (private IP only)
resource "azurerm_network_interface" "giri-nic2" {
  name                = "giri-nic2"
  location            = azurerm_resource_group.giridhar-rg2.location
  resource_group_name = azurerm_resource_group.giridhar-rg2.name
  ip_configuration {
    name                          = "giri-ipconfig2"
    subnet_id                     = azurerm_subnet.giri-subnet2.id
    private_ip_address_allocation = "Dynamic"
  }
}

# VM1 - East Asia - with public IP
resource "azurerm_linux_virtual_machine" "giri-vm1" {
  name                  = "giri-vm1"
  location              = azurerm_resource_group.giridhar-rg1.location
  resource_group_name   = azurerm_resource_group.giridhar-rg1.name
  size                  = "Standard_D2s_v3"
  admin_username        = var.admin_username
  network_interface_ids = [azurerm_network_interface.giri-nic1.id]
  admin_ssh_key {
    username   = var.admin_username
    public_key = var.public_key
  }
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}

# VM2 - Canada Central - private IP only
resource "azurerm_linux_virtual_machine" "giri-vm2" {
  name                  = "giri-vm2"
  location              = azurerm_resource_group.giridhar-rg2.location
  resource_group_name   = azurerm_resource_group.giridhar-rg2.name
  size                  = "Standard_D2s_v3"
  admin_username        = var.admin_username
  network_interface_ids = [azurerm_network_interface.giri-nic2.id]
  admin_ssh_key {
    username   = var.admin_username
    public_key = var.public_key
  }
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}
