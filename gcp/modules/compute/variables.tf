variable "project_id" {
  type = string
}

variable "app_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "region" {
  type = string
}

variable "network_name" {
  type = string
}

variable "private_subnet_name" {
  type = string
}

variable "machine_type" {
  type = string
}

variable "min_replicas" {
  type = number
}

variable "max_replicas" {
  type = number
}

variable "ssl_certificate_ids" {
  type    = list(string)
  default = []
}
