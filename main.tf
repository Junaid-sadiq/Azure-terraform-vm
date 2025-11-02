# Resource Group
resource "azurerm_resource_group" "rg" {
  name     = "azure_vms"
  location = "westeurope"
  tags = {
    environment = "assignment"
    project     = "cloud-migration"
  }
}

# Virtual Network
resource "azurerm_virtual_network" "vnet" {
  name                = "private-network"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

# Private Subnet
resource "azurerm_subnet" "private_subnet" {
  name                 = "private-subnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

# Public Security Group (for VM1)
resource "azurerm_network_security_group" "public_sg" {
  name                = "public-sg"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule {
    name                       = "SSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "HTTP"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    environment = "assignment"
  }
}

# Private Security Group (for VM2-4)
resource "azurerm_network_security_group" "private_sg" {
  name                = "private-sg"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule {
    name                       = "AllowPrivateNetwork"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "10.0.1.0/24"
    destination_address_prefix = "10.0.1.0/24"
  }

  tags = {
    environment = "assignment"
  }
}

# Public IP for VM1 only
resource "azurerm_public_ip" "vm1_pip" {
  name                = "vm1-public-ip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    environment = "assignment"
  }
}

# Network Interface for VM1 (with public IP)
resource "azurerm_network_interface" "vm1_nic" {
  name                = "vm1-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.private_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm1_pip.id
  }

  tags = {
    environment = "assignment"
  }
}

# Associate public and private security groups to VM1 NIC
resource "azurerm_network_interface_security_group_association" "vm1_public_sg" {
  network_interface_id      = azurerm_network_interface.vm1_nic.id
  network_security_group_id = azurerm_network_security_group.public_sg.id
}

# VM1 - Public facing VM
resource "azurerm_linux_virtual_machine" "vm1" {
  name                = "vm1-public"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = "Standard_B1s"
  admin_username      = "adminuser"

  network_interface_ids = [
    azurerm_network_interface.vm1_nic.id
  ]

  admin_ssh_key {
    username   = "adminuser"
    public_key = file("/Users/junaidsadiq/downloads/myVM_key.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  tags = {
    environment = "assignment"
    role        = "public-gateway"
  }
}

# Network Interface for VM2 (private only)
resource "azurerm_network_interface" "vm2_nic" {
  name                = "vm2-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.private_subnet.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = {
    environment = "assignment"
  }
}

# Associate private security group to VM2 NIC
resource "azurerm_network_interface_security_group_association" "vm2_private_sg" {
  network_interface_id      = azurerm_network_interface.vm2_nic.id
  network_security_group_id = azurerm_network_security_group.private_sg.id
}

# VM2 - Private VM
resource "azurerm_linux_virtual_machine" "vm2" {
  name                = "vm2-private"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = "Standard_B1s"
  admin_username      = "adminuser"

  network_interface_ids = [
    azurerm_network_interface.vm2_nic.id
  ]

  admin_ssh_key {
    username   = "adminuser"
    public_key = file("/Users/junaidsadiq/downloads/myVM_key.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  tags = {
    environment = "assignment"
    role        = "private"
  }
}

# Network Interface for VM3 (private only)
resource "azurerm_network_interface" "vm3_nic" {
  name                = "vm3-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.private_subnet.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = {
    environment = "assignment"
  }
}

# Associate private security group to VM3 NIC
resource "azurerm_network_interface_security_group_association" "vm3_private_sg" {
  network_interface_id      = azurerm_network_interface.vm3_nic.id
  network_security_group_id = azurerm_network_security_group.private_sg.id
}

# VM3 - Private VM
resource "azurerm_linux_virtual_machine" "vm3" {
  name                = "vm3-private"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = "Standard_B1s"
  admin_username      = "adminuser"

  network_interface_ids = [
    azurerm_network_interface.vm3_nic.id
  ]

  admin_ssh_key {
    username   = "adminuser"
    public_key = file("/Users/junaidsadiq/downloads/myVM_key.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  tags = {
    environment = "assignment"
    role        = "private"
  }
}

# Network Interface for VM4 (private only)
resource "azurerm_network_interface" "vm4_nic" {
  name                = "vm4-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.private_subnet.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = {
    environment = "assignment"
  }
}

# Associate private security group to VM4 NIC
resource "azurerm_network_interface_security_group_association" "vm4_private_sg" {
  network_interface_id      = azurerm_network_interface.vm4_nic.id
  network_security_group_id = azurerm_network_security_group.private_sg.id
}

# VM4 - Private VM
resource "azurerm_linux_virtual_machine" "vm4" {
  name                = "vm4-private"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = "Standard_B1s"
  admin_username      = "adminuser"

  network_interface_ids = [
    azurerm_network_interface.vm4_nic.id
  ]

  admin_ssh_key {
    username   = "adminuser"
    public_key = file("/Users/junaidsadiq/downloads/myVM_key.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  tags = {
    environment = "assignment"
    role        = "private"
  }
}
