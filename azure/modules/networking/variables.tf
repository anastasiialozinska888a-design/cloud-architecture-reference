variable "app_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "location" {
  type = string
}

variable "vnet_address_space" {
  type = list(string)
}

variable "public_subnet_prefix" {
  type = string
}

variable "private_subnet_prefix" {
  type = string
}

variable "data_subnet_prefix" {
  type = string
}
