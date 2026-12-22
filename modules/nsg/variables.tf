variable "name" {
  description = "Network Security Group name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group name"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}

variable "security_rules" {
  description = "Custom network security rules"

  type = list(object({
    name                       = string
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    destination_port_ranges    = list(string)
    source_address_prefix      = string
    destination_address_prefix = string
    description                = string
  }))

  default = []
}
