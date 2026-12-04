output "resource_group_name" {
  description = "Name of the created resource group."
  value       = azurerm_resource_group.this.name
}

output "resource_group_id" {
  description = "ID of the created resource group."
  value       = azurerm_resource_group.this.id
}

output "virtual_network_id" {
  description = "ID of the virtual network."
  value       = module.core_networking.virtual_network_id
}

output "virtual_network_address_space" {
  description = "Address space configured on the virtual network."
  value       = module.core_networking.virtual_network_address_space
}

output "public_subnet_id" {
  description = "ID of the public subnet."
  value       = module.core_networking.public_subnet_id
}

output "private_subnet_id" {
  description = "ID of the private subnet."
  value       = module.core_networking.private_subnet_id
}

output "public_nsg_id" {
  description = "ID of the public subnet network security group."
  value       = module.core_networking.public_nsg_id
}

output "private_nsg_id" {
  description = "ID of the private subnet network security group."
  value       = module.core_networking.private_nsg_id
}
