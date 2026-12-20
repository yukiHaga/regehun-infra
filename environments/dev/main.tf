module "network" {
  source  = "../../modules/network"
  project = "regehun"
  env     = "dev"
}

module "storage" {
  source            = "../../modules/storage"
  project           = "regehun"
  env               = "dev"
  front_domain_name = "https://regex-hunting.com"
}

module "database" {
  source                = "../../modules/database"
  project               = "regehun"
  env                   = "dev"
  vpc_id                = module.network.vpc_id
  private_db_subnet_ids = module.network.private_db_subnet_ids
}
