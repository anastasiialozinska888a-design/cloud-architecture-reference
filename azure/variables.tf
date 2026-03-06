variable "location" {
  type    = string
  default = "westeurope"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "app_name" {
  type    = string
  default = "threetier"
}

variable "vnet_address_space" {
  type    = list(string)
  default = ["10.0.0.0/16"]
}

variable "public_subnet_prefix" {
  type    = string
  default = "10.0.1.0/24"
}

variable "private_subnet_prefix" {
  type    = string
  default = "10.0.2.0/24"
}

variable "data_subnet_prefix" {
  type    = string
  default = "10.0.3.0/24"
}

variable "vm_sku" {
  type    = string
  default = "Standard_B2s"
}

variable "vmss_min_count" {
  type    = number
  default = 2
}

variable "vmss_max_count" {
  type    = number
  default = 6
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

variable "sql_sku" {
  type    = string
  default = "GP_Gen5_2"
}

variable "db_name" {
  type    = string
  default = "appdb"
}

variable "db_admin_login" {
  type      = string
  sensitive = true
}

variable "db_admin_password" {
  type      = string
  sensitive = true
}

variable "redis_capacity" {
  type    = number
  default = 1
}

variable "redis_family" {
  type    = string
  default = "C"
}

variable "redis_sku" {
  type    = string
  default = "Standard"
}

variable "alert_email" {
  type    = string
  default = ""
}
