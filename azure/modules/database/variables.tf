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

variable "vnet_id" {
  type = string
}

variable "data_subnet_id" {
  type = string
}

variable "db_name" {
  type = string
}

variable "db_admin_login" {
  type      = string
  sensitive = true
}

variable "db_admin_password" {
  type      = string
  sensitive = true
}

variable "sql_sku" {
  type = string
}

variable "redis_capacity" {
  type = number
}

variable "redis_family" {
  type = string
}

variable "redis_sku" {
  type = string
}
