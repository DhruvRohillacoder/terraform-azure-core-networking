output "virtual_network_id" {
  description = "ID of the virtual network."
  value       = azurerm_virtual_network.this.id
}

output "virtual_network_address_space" {
  description = "Address space configured on the virtual network."
  value       = azurerm_virtual_network.this.address_space
}

output "public_subnet_id" {
  description = "ID of the public subnet."
  value       = azurerm_subnet.public.id
}

output "private_subnet_id" {
  description = "ID of the private subnet."
  value       = azurerm_subnet.private.id
}

output "public_nsg_id" {
  description = "ID of the public subnet network security group."
  value       = azurerm_network_security_group.public.id
}

output "private_nsg_id" {
  description = "ID of the private subnet network security group."
  value       = azurerm_network_security_group.private.id
}
