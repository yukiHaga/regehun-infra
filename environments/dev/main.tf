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
}

