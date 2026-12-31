variable "project" {
  type        = string
  description = "プロジェクト名（regehun）"
}

variable "env" {
  type        = string
  description = "環境名（dev, prodなど）"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "ALB配置用のパブリックサブネットIDリスト（2つ）"
}

variable "private_app_subnet_ids" {
  type        = list(string)
  description = "ECS用EC2配置用のプライベートサブネットIDリスト（2つ）"
}

variable "api_domain_name" {
  type        = string
  description = "API用ドメイン名（例: https://regex-hunting.com）"
}

variable "front_domain_name" {
  type        = string
  description = "フロント用ドメイン名（RailsのCORS許可環境変数用）"
}

variable "ecr_repository_url" {
  type        = string
  description = "ECRリポジトリURL"
}

variable "uploads_bucket_id" {
  type        = string
  description = "画像入稿用S3バケット名"
}

variable "uploads_bucket_arn" {
  type        = string
  description = "画像入稿用S3バケットARN"
}

variable "db_endpoint" {
  type        = string
  description = "RDS接続先ホスト名"
}

variable "db_name" {
  type        = string
  description = "DB名"
}

variable "db_username" {
  type        = string
  description = "DBユーザー名"
}

variable "db_password_ssm_arn" {
  type        = string
  description = "SSM Parameter StoreのDB_PASSWORDのARN"
}

variable "secret_key_base_ssm_arn" {
  type        = string
  description = "SSM Parameter StoreのSECRET_KEY_BASEのARN"
}


variable "container_port" {
  type        = number
  description = "Railsコンテナの待ち受けポート（Pumaのデフォルトは3000）"
  default     = 3000
}

variable "health_check_path" {
  type        = string
  description = "ALBヘルスチェック用パス（Railsの標準は /up）"
  default     = "/up"
}

variable "ec2_instance_type" {
  type        = string
  description = "ECSホスト用EC2インスタンスタイプ"
  default     = "t4g.small"
}

variable "my_ipv4_list" {
  type    = list(string)
  default = []
}