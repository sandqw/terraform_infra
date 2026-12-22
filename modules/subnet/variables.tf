
variable "name" {
  description = "Subnet name"
  type        = string

  validation {
    condition     = length(trimspace(var.name)) > 0
    error_message = "Subnet name must not be empty."
  }
}

variable "resource_group_name" {
  description = "Resource Group name"
  type        = string
}

variable "virtual_network_name" {
  description = "VNet name"
  type        = string
}

variable "address_prefixes" {
  description = "Subnet CIDR ranges"
  type        = list(string)

  validation {
    condition = (
      length(var.address_prefixes) > 0 &&
      alltrue([for prefix in var.address_prefixes : can(cidrhost(prefix, 0))])
    )
    error_message = "Provide at least one valid IPv4 or IPv6 CIDR prefix."
  }
}

variable "service_endpoints" {
  description = "Azure service endpoints"
  type        = list(string)
  default     = []
}

