output "cloudfront_domain" {
  value = aws_cloudfront_distribution.main.domain_name
}

output "alb_dns_name" {
  value = module.compute.alb_dns_name
}

output "db_endpoint" {
  value     = module.database.db_cluster_endpoint
  sensitive = true
}

output "db_reader_endpoint" {
  value     = module.database.db_reader_endpoint
  sensitive = true
}

output "redis_endpoint" {
  value     = module.database.redis_primary_endpoint
  sensitive = true
}
