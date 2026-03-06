variable "app_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "public_subnet_id" {
  type = string
}

variable "private_subnet_id" {
  type = string
}

variable "vm_sku" {
  type = string
}

variable "vmss_min_count" {
  type = number
}

variable "vmss_max_count" {
  type = number
}

variable "ssh_public_key" {
  type      = string
  sensitive = true
}

variable "ssl_certificate_pfx" {
  type      = string
  sensitive = true
  default   = ""
}

variable "ssl_certificate_password" {
  type      = string
  sensitive = true
  default   = ""
}
