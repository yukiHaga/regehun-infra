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
