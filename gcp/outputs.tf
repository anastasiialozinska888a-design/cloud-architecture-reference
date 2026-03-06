output "load_balancer_ip" {
  value = module.compute.load_balancer_ip
}

output "db_connection_name" {
  value = module.database.db_connection_name
}

output "db_private_ip" {
  value     = module.database.db_private_ip
  sensitive = true
}

output "redis_host" {
  value     = module.database.redis_host
  sensitive = true
}
