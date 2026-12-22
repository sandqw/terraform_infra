variable "name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "dns_prefix" {
  type = string
}

variable "node_subnet_id" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
