resource "google_compute_instance_template" "app" {
  name_prefix  = "${var.app_name}-${var.environment}-"
  machine_type = var.machine_type
  project      = var.project_id

  disk {
    source_image = "projects/debian-cloud/global/images/family/debian-12"
    auto_delete  = true
    boot         = true
    disk_size_gb = 20
  }

  network_interface {
    network    = var.network_name
    subnetwork = var.private_subnet_name
  }

  tags = ["app-server"]

  labels = {
    environment = var.environment
    app         = var.app_name
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_health_check" "app" {
  name    = "${var.app_name}-${var.environment}-hc"
  project = var.project_id

  http_health_check {
    port         = 8080
    request_path = "/health"
  }
}

resource "google_compute_region_instance_group_manager" "app" {
  name               = "${var.app_name}-${var.environment}-mig"
  base_instance_name = "${var.app_name}-${var.environment}-app"
  region             = var.region
  project            = var.project_id

  version {
    instance_template = google_compute_instance_template.app.id
  }

  named_port {
    name = "http"
    port = 8080
  }

  auto_healing_policies {
    health_check      = google_compute_health_check.app.id
    initial_delay_sec = 60
  }
}

resource "google_compute_region_autoscaler" "app" {
  name    = "${var.app_name}-${var.environment}-autoscaler"
  region  = var.region
  target  = google_compute_region_instance_group_manager.app.id
  project = var.project_id

  autoscaling_policy {
    min_replicas    = var.min_replicas
    max_replicas    = var.max_replicas
    cooldown_period = 60

    cpu_utilization {
      target = 0.7
    }
  }
}

resource "google_compute_backend_service" "app" {
  name                  = "${var.app_name}-${var.environment}-backend"
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL"
  project               = var.project_id

  backend {
    group           = google_compute_region_instance_group_manager.app.instance_group
    balancing_mode  = "UTILIZATION"
    capacity_scaler = 1.0
  }

  health_checks = [google_compute_health_check.app.id]
}

resource "google_compute_url_map" "app" {
  name            = "${var.app_name}-${var.environment}-url-map"
  default_service = google_compute_backend_service.app.id
  project         = var.project_id
}

resource "google_compute_target_https_proxy" "app" {
  name    = "${var.app_name}-${var.environment}-https-proxy"
  url_map = google_compute_url_map.app.id
  project = var.project_id

  ssl_certificates = var.ssl_certificate_ids
}

resource "google_compute_global_forwarding_rule" "app" {
  name                  = "${var.app_name}-${var.environment}-https"
  target                = google_compute_target_https_proxy.app.id
  port_range            = "443"
  load_balancing_scheme = "EXTERNAL"
  project               = var.project_id
}
