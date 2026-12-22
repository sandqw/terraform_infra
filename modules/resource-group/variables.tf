variable "name" {
  description = "Azure Resource Group name"
  type        = string

  validation {
    condition     = length(trimspace(var.name)) >= 1 && length(var.name) <= 90
    error_message = "Resource Group name must contain 1 to 90 characters."
  }
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}
