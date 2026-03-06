module "networking" {
  source = "./modules/networking"

  project_id          = var.project_id
  app_name            = var.app_name
  environment         = var.environment
  region              = var.region
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  data_subnet_cidr    = var.data_subnet_cidr
}

module "compute" {
  source = "./modules/compute"

  project_id          = var.project_id
  app_name            = var.app_name
  environment         = var.environment
  region              = var.region
  network_name        = module.networking.network_name
  private_subnet_name = module.networking.private_subnet_name
  machine_type        = var.machine_type
  min_replicas        = var.min_replicas
  max_replicas        = var.max_replicas
}

module "database" {
  source = "./modules/database"

  project_id      = var.project_id
  app_name        = var.app_name
  environment     = var.environment
  region          = var.region
  network_id      = module.networking.network_id
  db_name         = var.db_name
  db_user         = var.db_user
  db_password     = var.db_password
  db_tier         = var.db_tier
  redis_tier      = var.redis_tier
  redis_memory_gb = var.redis_memory_gb
}

resource "google_monitoring_alert_policy" "high_cpu" {
  display_name = "${var.app_name}-${var.environment}-high-cpu"
  combiner     = "OR"
  project      = var.project_id

  conditions {
    display_name = "CPU utilization > 80%"

    condition_threshold {
      filter          = "resource.type = \"gce_instance\" AND metric.type = \"compute.googleapis.com/instance/cpu/utilization\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = 0.8

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }

  notification_channels = var.alert_email != "" ? [google_monitoring_notification_channel.email[0].name] : []
}

resource "google_monitoring_notification_channel" "email" {
  count        = var.alert_email != "" ? 1 : 0
  display_name = "${var.app_name}-${var.environment}-email-alerts"
  type         = "email"
  project      = var.project_id

  labels = {
    email_address = var.alert_email
  }
}
