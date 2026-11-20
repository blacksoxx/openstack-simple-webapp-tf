module "network" {
  source = "../../modules/network"

  name_prefix           = var.name_prefix
  subnet_cidr           = var.subnet_cidr
  external_network_name = var.external_network_name
}

module "security" {
  source = "../../modules/security"

  name_prefix       = var.name_prefix
  allowed_web_cidrs = var.allowed_web_cidrs
  enable_ssh        = var.enable_ssh
  allowed_ssh_cidrs = var.allowed_ssh_cidrs
}

module "compute" {
  source = "../../modules/compute"

  name_prefix           = var.name_prefix
  image_name            = var.image_name
  flavor_name           = var.flavor_name
  network_id            = module.network.network_id
  subnet_id             = module.network.subnet_id
  security_group_ids    = [module.security.security_group_id]
  external_network_name = module.network.external_network_name
  key_pair_name         = var.key_pair_name
  data_volume_size_gb   = var.data_volume_size_gb
  app_title             = var.app_title
}
