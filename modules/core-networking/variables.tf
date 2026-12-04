variable "name_prefix" {
  description = "Short lowercase prefix for resource names."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the networking resources."
  type        = string
}

variable "location" {
  description = "Azure region for networking resources."
  type        = string
}

variable "vnet_address_space" {
  description = "IPv4 address space(s) for the virtual network."
  type        = list(string)
}

variable "public_subnet_cidr" {
  description = "IPv4 CIDR for the public-facing subnet."
  type        = string
}

variable "private_subnet_cidr" {
  description = "IPv4 CIDR for the private subnet."
  type        = string
}

variable "ssh_source_cidr" {
  description = "Trusted IPv4 source CIDR allowed to SSH to the public subnet."
  type        = string
}

variable "tags" {
  description = "Tags applied to all networking resources."
  type        = map(string)
}
