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

variable "vpc_cidr" {
  type        = string
  description = "VPCのCIDR（DBセキュリティグループの許可範囲）"
  default     = "10.0.0.0/16"
}

variable "private_db_subnet_ids" {
  type        = list(string)
  description = "DB配置用のプライベートサブネットIDリスト（2つ）"
}

variable "db_name" {
  type        = string
  description = "初期作成するデータベース名"
  default     = "regehun_dev"
}

variable "db_username" {
  type        = string
  description = "DBのマスターユーザー名"
  default     = "admin"
}

variable "instance_class" {
  type        = string
  description = "RDSのインスタンスタイプ"
  default     = "db.t4g.micro"
}
