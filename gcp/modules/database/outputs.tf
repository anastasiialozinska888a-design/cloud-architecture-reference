output "db_connection_name" {
  value = google_sql_database_instance.main.connection_name
}

output "db_private_ip" {
  value     = google_sql_database_instance.main.private_ip_address
  sensitive = true
}

output "redis_host" {
  value     = google_redis_instance.main.host
  sensitive = true
}

output "redis_port" {
  value = google_redis_instance.main.port
}
