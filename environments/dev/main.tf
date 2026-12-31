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

data "aws_ssm_parameter" "secret_key_base" {
  name = "/regehun/dev/SECRET_KEY_BASE"
}

module "ecs" {
  source = "../../modules/ecs"

  project = "regehun"
  env     = "dev"

  vpc_id                 = module.network.vpc_id
  public_subnet_ids      = module.network.public_subnet_ids
  private_app_subnet_ids = module.network.private_app_subnet_ids

  api_domain_name   = "dev-api.regex-hunting.com" # ← フェーズ1で作成したAPI用ACM証明書のドメイン名に合わせる
  front_domain_name = "dev.regex-hunting.com"     # ← フロント用ドメイン名に合わせる

  ecr_repository_url = module.storage.ecr_repository_url
  uploads_bucket_id  = module.storage.uploads_bucket_id
  uploads_bucket_arn = module.storage.uploads_bucket_arn

  db_endpoint             = module.database.db_endpoint # ポート(:3306)なしの出力を渡す
  db_name                 = "regehun_dev"
  db_username             = "admin"
  db_password_ssm_arn     = module.database.db_password_ssm_arn
  secret_key_base_ssm_arn = data.aws_ssm_parameter.secret_key_base.arn
  my_ipv4_list = var.my_ipv4_list
}

module "cdn" {
  source = "../../modules/cdn"

  providers = {
    aws.virginia = aws.virginia
  }

  project = "regehun"
  env     = "dev"

  front_domain_name = "dev.regex-hunting.com"
  api_domain_name   = "dev-api.regex-hunting.com"

  # storage モジュールからの出力（変数名は modules/storage/outputs.tf に合わせてください）
  front_bucket_id                   = module.storage.front_bucket_id
  front_bucket_arn                  = module.storage.front_bucket_arn
  front_bucket_regional_domain_name = module.storage.front_bucket_regional_domain_name

  # ecs モジュールからの出力
  alb_dns_name = module.ecs.alb_dns_name
  alb_zone_id  = module.ecs.alb_zone_id
  my_ipv4_list = var.my_ipv4_list
}
