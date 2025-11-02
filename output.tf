output "vm1_public_ip" {
  description = "Public IP address of VM1 (gateway VM)"
  value       = azurerm_public_ip.vm1_pip.ip_address
}

output "vm1_private_ip" {
  description = "Private IP address of VM1"
  value       = azurerm_network_interface.vm1_nic.ip_configuration[0].private_ip_address
}

output "vm2_private_ip" {
  description = "Private IP address of VM2"
  value       = azurerm_network_interface.vm2_nic.ip_configuration[0].private_ip_address
}

output "vm3_private_ip" {
  description = "Private IP address of VM3"
  value       = azurerm_network_interface.vm3_nic.ip_configuration[0].private_ip_address
}

output "vm4_private_ip" {
  description = "Private IP address of VM4"
  value       = azurerm_network_interface.vm4_nic.ip_configuration[0].private_ip_address
}

output "ssh_connection_command" {
  description = "SSH command to connect to VM1"
  value       = "ssh adminuser@${azurerm_public_ip.vm1_pip.ip_address}"
}

output "private_network_cidr" {
  description = "Private network CIDR block"
  value       = azurerm_subnet.private_subnet.address_prefixes[0]
}