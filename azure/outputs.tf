output "gateway_public_ip" {
  value = module.compute.gateway_public_ip
}

output "postgres_fqdn" {
  value     = module.database.postgres_fqdn
  sensitive = true
}

output "redis_hostname" {
  value     = module.database.redis_hostname
  sensitive = true
}
