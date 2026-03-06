module "networking" {
  source = "./modules/networking"

  app_name              = var.app_name
  environment           = var.environment
  location              = var.location
  vnet_address_space    = var.vnet_address_space
  public_subnet_prefix  = var.public_subnet_prefix
  private_subnet_prefix = var.private_subnet_prefix
  data_subnet_prefix    = var.data_subnet_prefix
}

module "compute" {
  source = "./modules/compute"

  app_name            = var.app_name
  environment         = var.environment
  location            = var.location
  resource_group_name = module.networking.resource_group_name
  public_subnet_id    = module.networking.public_subnet_id
  private_subnet_id   = module.networking.private_subnet_id
  vm_sku              = var.vm_sku
  vmss_min_count      = var.vmss_min_count
  vmss_max_count      = var.vmss_max_count
  ssh_public_key      = var.ssh_public_key
}

module "database" {
  source = "./modules/database"

  app_name            = var.app_name
  environment         = var.environment
  location            = var.location
  resource_group_name = module.networking.resource_group_name
  vnet_id             = module.networking.vnet_id
  data_subnet_id      = module.networking.data_subnet_id
  db_name             = var.db_name
  db_admin_login      = var.db_admin_login
  db_admin_password   = var.db_admin_password
  sql_sku             = var.sql_sku
  redis_capacity      = var.redis_capacity
  redis_family        = var.redis_family
  redis_sku           = var.redis_sku
}
