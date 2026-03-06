output "vm1_public_ip" {
  value = azurerm_public_ip.giri-pip1.ip_address
}

output "vm2_private_ip" {
  value = azurerm_network_interface.giri-nic2.private_ip_address
}
