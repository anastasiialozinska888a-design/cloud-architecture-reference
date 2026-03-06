output "load_balancer_ip" {
  value = google_compute_global_forwarding_rule.app.ip_address
}

output "backend_service_id" {
  value = google_compute_backend_service.app.id
}

output "instance_group" {
  value = google_compute_region_instance_group_manager.app.instance_group
}
