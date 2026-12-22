variable "name" {
  type        = string
  description = "Private DNS zone name"
}

variable "resource_group_name" {
  type        = string
  description = "Resource Group name"
}

variable "virtual_network_id" {
  type        = string
  description = "VNet resource ID"
}

variable "registration_enabled" {
  type    = bool
  default = false
}
