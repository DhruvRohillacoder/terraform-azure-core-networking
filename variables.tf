variable "resource_group_name" {
  description = "Name of the Azure resource group to create."
  type        = string
}

variable "location" {
  description = "Azure region for the resource group and networking resources."
  type        = string
  default     = "eastus"
}

variable "name_prefix" {
  description = "Short lowercase prefix used to name networking resources."
  type        = string
  default     = "core-network"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,29}$", var.name_prefix))
    error_message = "name_prefix must be 1-30 lowercase letters, digits, or hyphens and start with a letter or digit."
  }
}

variable "vnet_address_space" {
  description = "IPv4 address space(s) for the virtual network."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "public_subnet_cidr" {
  description = "IPv4 CIDR for the public-facing subnet."
  type        = string
  default     = "10.0.1.0/24"

  validation {
    condition     = can(cidrnetmask(var.public_subnet_cidr))
    error_message = "public_subnet_cidr must be a valid IPv4 CIDR."
  }
}

variable "private_subnet_cidr" {
  description = "IPv4 CIDR for the private subnet."
  type        = string
  default     = "10.0.2.0/24"

  validation {
    condition     = can(cidrnetmask(var.private_subnet_cidr))
    error_message = "private_subnet_cidr must be a valid IPv4 CIDR."
  }
}

variable "ssh_source_cidr" {
  description = "Trusted IPv4 source CIDR allowed to SSH to the public subnet. Never use 0.0.0.0/0."
  type        = string
  sensitive   = false

  validation {
    condition     = can(cidrnetmask(var.ssh_source_cidr)) && var.ssh_source_cidr != "0.0.0.0/0"
    error_message = "ssh_source_cidr must be a valid IPv4 CIDR and must not be 0.0.0.0/0. Use your trusted IP (typically a /32)."
  }
}

variable "tags" {
  description = "Tags applied to the resource group and all networking resources."
  type        = map(string)
  default = {
    managed_by = "terraform"
    project    = "azure-core-networking"
  }
}
